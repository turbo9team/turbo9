// [TURBO9_HEADER_START]
//////////////////////////////////////////////////////////////////////////////
//                          Turbo9 Microprocessor IP
//////////////////////////////////////////////////////////////////////////////
// Website: www.turbo9.org
// Contact: team[at]turbo9[dot]org
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_LICENSE_START]
// BSD-1-Clause
//
// Copyright (c) 2020-2023
// Kevin Phillipson
// Michael Rywalt
// All rights reserved.
//
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions are met:
//
// 1. Redistributions of source code must retain the above copyright notice,
//    this list of conditions and the following disclaimer.
//
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
// AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
// IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
// ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDERS AND CONTRIBUTORS BE
// LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
// CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
// SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
// INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
// CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
// ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
// POSSIBILITY OF SUCH DAMAGE.
// [TURBO9_LICENSE_END]
//////////////////////////////////////////////////////////////////////////////
// Engineer: Kevin Phillipson
// Description: Target independent SoC top level for the Turbo9 (8-bit bus)
//

  ////////////// Memory Map
  //
  //
  // Boot ROM (Vector Table): FFFF - FFF0
  //
  // FFFE : FFFF  RESET_VECTOR
  // FFFC : FFFD  NMI_VECTOR
  // FFFA : FFFB  SWI_VECTOR
  // FFF8 : FFF9  IRQ_VECTOR
  // FFF6 : FFF7  FIRQ_VECTOR
  // FFF4 : FFF5  SWI2_VECTOR
  // FFF2 : FFF3  SWI3_VECTOR
  // FFF0 : FFF1  RESERVED_VECTOR
  //
  //
  // I/O Space: FF1F - FF00
  //
  // FF1F         GPI_PORT_0        (read)
  // FF1E         GPI_PORT_1        (read)
  // FF1D         GPI_PORT_2        (read)
  // FF1C         GPI_PORT_3        (read)
  // FF1B         GPI_PORT_4        (read)
  // FF1A         GPI_PORT_5        (read)
  // FF18 : FF19  Reserved          (reads 0)
  // FF17         GPO_PORT_0        (read)  /  GPO_PORT_0   (write)
  // FF16         GPO_PORT_1        (read)  /  GPO_PORT_1   (write)
  // FF15         GPO_PORT_2        (read)  /  GPO_PORT_2   (write)
  // FF14         GPO_PORT_3        (read)  /  GPO_PORT_3   (write)
  // FF13         GPO_PORT_4        (read)  /  GPO_PORT_4   (write)
  // FF12         GPO_PORT_5        (read)  /  GPO_PORT_5   (write)
  // FF0C : FF11  Reserved          (reads 0)
  // FF0B         ACIA_STATUS       (read)
  // FF0A         ACIA_RX_DATA      (read)  /  ACIA_TX_DATA (write)
  // FF07 : FF09  Reserved          (reads 0)
  // FF06         RTI_CNT_CTRL      (read)  /  RTI_CNT_CTRL (write)
  // FF02 : FF05  RTI_CNT[31:0]     (read, FF02 latches FF03-FF05)
  // FF01         Reserved          (reads 0)
  // FF00         SOC_CFG           (read)  /  SOC_CFG      (write)
  //                {7'd0, ROM_EN}
  //
  // Every write also goes to the RAM underneath, which I/O reads never see.
  // That needs the full 64K: a smaller RAM would mirror I/O writes into low RAM.
  //
  //
  // Boot ROM (RAM overlay when enabled): FFEF - FC00
  //
  //
  // General RAM: FBFF - 0000
  //
  //


//////////////////////////////////////////////////////////////////////////////
// History:
// 07.14.2023 - Kevin Phillipson
//   File header added
// 12.06.2026 - Kevin Phillipson
//   Memory map, boot ROM overlay and hard/soft reset split to match soc_top_s
// 12.07.2026 - Kevin Phillipson
//   Write enables and ACIA read gated with STB, like soc_top_s
// 01.01.2027 - Kevin Phillipson
//   32 byte I/O block, six GPI and six GPO ports, every write goes to RAM
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                                MODULE
/////////////////////////////////////////////////////////////////////////////
`include "turbo9_rtl_config.vh"

module soc_top
#(
  parameter TURBO9_SOC_RAM_ADDR_WIDTH = 16, // SoC RAM Address Width: 16=64K
  parameter TURBO9_SOC_ROM_ADDR_WIDTH =  9, // SoC ROM Address Width:  9=512
  parameter TURBO9_SOC_WB_PIPELINE_REG = 0, // SoC WB Pipeline Registers: True=1, False=0
  parameter TURBO9_CPU_WB_PIPELINE_REG = 0, // CPU WB Pipeline Registers: True=1, False=0
  parameter TURBO9_CPU_QUEUE_SIZE = 6 // CPU Fetch Queue Size: 6=Default, 4=Min, 7=Max
)
(
  // Inputs: Clock & Reset
  input          HARD_RST_I, // Hard Reset. Active high and synchronized to CLK_I
  input          SOFT_RST_I, // Soft Reset. Active high and synchronized to CLK_I
  input          CLK_I, // Clock

  // Inputs
  input          RXD_PIN_I,
  input   [7:0]  GPI_PORT_0_I,
  input   [7:0]  GPI_PORT_1_I,
  input   [7:0]  GPI_PORT_2_I,
  input   [7:0]  GPI_PORT_3_I,
  input   [7:0]  GPI_PORT_4_I,
  input   [7:0]  GPI_PORT_5_I,

  // Outputs
  output         TXD_PIN_O,
  output   [7:0] GPO_PORT_0_O,
  output   [7:0] GPO_PORT_1_O,
  output   [7:0] GPO_PORT_2_O,
  output   [7:0] GPO_PORT_3_O,
  output   [7:0] GPO_PORT_4_O,
  output   [7:0] GPO_PORT_5_O
);

/////////////////////////////////////////////////////////////////////////////
//                             INTERNAL SIGNALS
/////////////////////////////////////////////////////////////////////////////

wire  [3:0] turbo9_tgd_o;
reg   [3:0] turbo9_tgd_reg;
localparam  turbo9_tgd_rst = 4'b0000;

wire [15:0] turbo9_adr;
reg  [15:0] turbo9_adr_reg;
localparam  turbo9_adr_rst = 16'h0000;

wire  [7:0] turbo9_wr_dat;
reg   [7:0] turbo9_rd_dat;

wire        turbo9_stb;
reg         turbo9_ack;
wire        turbo9_we;
wire        turbo9_we_en = turbo9_we  & turbo9_stb;
wire        turbo9_re_en = ~turbo9_we & turbo9_stb;
reg         turbo9_re_en_reg;
localparam  turbo9_re_en_rst = 1'b0;

wire  [7:0] acia_data_rd_dat;
wire  [7:0] acia_status_rd_dat;

reg         acia_data_wr_en;
reg         acia_data_rd_en;

reg         rti_cnt_ctrl_wr_en;
reg         rti_cnt_rd_msb;
wire  [7:0] rti_cnt_ctrl_dat;

reg         soc_cfg_wr_en;
reg         soc_cfg_rom_en_reg;
localparam  soc_cfg_rom_en_rst = 1'b1;
wire  [7:0] soc_cfg_rd_dat = {7'd0, soc_cfg_rom_en_reg};

wire        mem_clk;
wire        ram_we = turbo9_we_en; // no decode, every write goes to RAM
wire  [7:0] ram_rd_dat;
wire  [7:0] rom_rd_dat;
wire  [7:0] mem_rd_dat = (soc_cfg_rom_en_reg) ? rom_rd_dat : ram_rd_dat;

wire  [7:0] gpi_port_0_rd_dat;
wire  [7:0] gpi_port_1_rd_dat;
wire  [7:0] gpi_port_2_rd_dat;
wire  [7:0] gpi_port_3_rd_dat;
wire  [7:0] gpi_port_4_rd_dat;
wire  [7:0] gpi_port_5_rd_dat;

reg         gpo_port_0_wr_en;
reg         gpo_port_1_wr_en;
reg         gpo_port_2_wr_en;
reg         gpo_port_3_wr_en;
reg         gpo_port_4_wr_en;
reg         gpo_port_5_wr_en;

wire  [7:0] gpo_port_0_rd_dat;
wire  [7:0] gpo_port_1_rd_dat;
wire  [7:0] gpo_port_2_rd_dat;
wire  [7:0] gpo_port_3_rd_dat;
wire  [7:0] gpo_port_4_rd_dat;
wire  [7:0] gpo_port_5_rd_dat;

wire [31:0] rti_cnt_rd_dat;
wire        rti_cnt_irq;


/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                                REGISTERS
/////////////////////////////////////////////////////////////////////////////

  turbo9
  #(
    .TURBO9_CPU_WB_PIPELINE_REG (TURBO9_CPU_WB_PIPELINE_REG), // CPU WB Pipeline Registers: True=1, False=0
    .TURBO9_CPU_QUEUE_SIZE      (TURBO9_CPU_QUEUE_SIZE) // CPU Fetch Queue Size: 6=Default, 4=Min, 7=Max
  )
  I_turbo9
  (
    // Inputs: Clock & Reset
    .RST_I  (SOFT_RST_I),
    .CLK_I  (CLK_I),

    // Inputs: Interrupts (IRQ from the RTI counter, FIRQ/NMI tied off)
    .IRQ_I  (rti_cnt_irq),
    .FIRQ_I (1'b0),
    .NMI_I  (1'b0),

    // Inputs
    .DAT_I   (turbo9_rd_dat),
    .TGD_I   (turbo9_tgd_reg),
    .ACK_I   (turbo9_ack),
    .STALL_I (1'b0),

    // Outputs
    .ADR_O   (turbo9_adr),
    .DAT_O   (turbo9_wr_dat),
    .TGD_O   (turbo9_tgd_o),
    .WE_O    (turbo9_we),
    .STB_O   (turbo9_stb),
    .CYC_O   ()
  );

generate
  if (TURBO9_SOC_WB_PIPELINE_REG) begin: gen_soc_pipeline_reg
  //
  assign mem_clk = CLK_I;
  //
  // Wishbone Pipeline Registers
`ifdef TURBO9_RTL_SYNC_RESET
  always @(posedge CLK_I) begin
`else
  always @(posedge CLK_I, posedge SOFT_RST_I) begin
`endif
    if (SOFT_RST_I) begin
      turbo9_adr_reg   <= turbo9_adr_rst;
      turbo9_ack       <= 1'b0;
      turbo9_tgd_reg   <= turbo9_tgd_rst;
      turbo9_re_en_reg <= turbo9_re_en_rst;
    end else begin
      turbo9_adr_reg   <= turbo9_adr;
      turbo9_ack       <= turbo9_stb;
      turbo9_tgd_reg   <= turbo9_tgd_o;
      turbo9_re_en_reg <= turbo9_re_en;
    end
  end
  //
  end else begin: gen_soc_no_pipeline_reg
  //
  assign mem_clk = ~CLK_I;
  //
  always @* begin
    turbo9_adr_reg   = turbo9_adr;
    turbo9_ack       = turbo9_stb;
    turbo9_tgd_reg   = turbo9_tgd_o;
    turbo9_re_en_reg = turbo9_re_en;
  end
  //
  end
endgenerate


  // Write Enables
  always @* begin
    // Defaults
    gpo_port_0_wr_en   = 1'b0;
    gpo_port_1_wr_en   = 1'b0;
    gpo_port_2_wr_en   = 1'b0;
    gpo_port_3_wr_en   = 1'b0;
    gpo_port_4_wr_en   = 1'b0;
    gpo_port_5_wr_en   = 1'b0;
    acia_data_wr_en    = 1'b0;
    rti_cnt_ctrl_wr_en = 1'b0;
    soc_cfg_wr_en      = 1'b0;
    //
    case (turbo9_adr)
      /////////// FF1F - FF00 : I/O Space
      16'hFF17: gpo_port_0_wr_en   = turbo9_we_en;
      16'hFF16: gpo_port_1_wr_en   = turbo9_we_en;
      16'hFF15: gpo_port_2_wr_en   = turbo9_we_en;
      16'hFF14: gpo_port_3_wr_en   = turbo9_we_en;
      16'hFF13: gpo_port_4_wr_en   = turbo9_we_en;
      16'hFF12: gpo_port_5_wr_en   = turbo9_we_en;
      16'hFF0A: acia_data_wr_en    = turbo9_we_en;
      16'hFF06: rti_cnt_ctrl_wr_en = turbo9_we_en;
      16'hFF00: soc_cfg_wr_en      = turbo9_we_en;
      default: ;
    endcase
  end


  // RAM
  syncram
  #(
    .RAM_BYTE_WIDTH (1),
    .RAM_ADDR_WIDTH (TURBO9_SOC_RAM_ADDR_WIDTH) // RAM Address Width: 16=64K
  )
  I_syncram
  (
    .CLK_I  (mem_clk),
    .WE_I   (ram_we),
    .ADR_I  (turbo9_adr[TURBO9_SOC_RAM_ADDR_WIDTH-1:0]),
    .DAT_I  (turbo9_wr_dat),
    .DAT_O  (ram_rd_dat)
  );


  // ROM
  syncrom
  #(
    .ROM_BYTE_WIDTH (1),
    .ROM_ADDR_WIDTH (TURBO9_SOC_ROM_ADDR_WIDTH), // ROM Address Width: 9=512
    .ROM_INIT_FILE  ("turbo9_boot.hex")          // ROM Init File: Turbo9 Bootloader
  )
  I_syncrom
  (
    .CLK_I  (mem_clk),
    .ADR_I  (turbo9_adr[TURBO9_SOC_ROM_ADDR_WIDTH-1:0]),
    .DAT_O  (rom_rd_dat)
  );


  // SoC Configuration Register
`ifdef TURBO9_RTL_SYNC_RESET
  always @(posedge CLK_I) begin
`else
  always @(posedge CLK_I, posedge HARD_RST_I) begin
`endif
    if (HARD_RST_I) begin
      soc_cfg_rom_en_reg <= soc_cfg_rom_en_rst;
    end else if (soc_cfg_wr_en) begin
      soc_cfg_rom_en_reg <= turbo9_wr_dat[0];
    end
  end


  // Input Ports
  gpi_port I_gpi_port_0
  (
    .CLK_I      (CLK_I            ),
    .GPI_PORT_I (GPI_PORT_0_I     ),
    .DAT_O      (gpi_port_0_rd_dat)
  );

  gpi_port I_gpi_port_1
  (
    .CLK_I      (CLK_I            ),
    .GPI_PORT_I (GPI_PORT_1_I     ),
    .DAT_O      (gpi_port_1_rd_dat)
  );

  gpi_port I_gpi_port_2
  (
    .CLK_I      (CLK_I            ),
    .GPI_PORT_I (GPI_PORT_2_I     ),
    .DAT_O      (gpi_port_2_rd_dat)
  );

  gpi_port I_gpi_port_3
  (
    .CLK_I      (CLK_I            ),
    .GPI_PORT_I (GPI_PORT_3_I     ),
    .DAT_O      (gpi_port_3_rd_dat)
  );

  gpi_port I_gpi_port_4
  (
    .CLK_I      (CLK_I            ),
    .GPI_PORT_I (GPI_PORT_4_I     ),
    .DAT_O      (gpi_port_4_rd_dat)
  );

  gpi_port I_gpi_port_5
  (
    .CLK_I      (CLK_I            ),
    .GPI_PORT_I (GPI_PORT_5_I     ),
    .DAT_O      (gpi_port_5_rd_dat)
  );


  // Output Ports
  gpo_port I_gpo_port_0
  (
    .CLK_I      (CLK_I            ),
    .RST_I      (SOFT_RST_I       ),
    .WE_I       (gpo_port_0_wr_en ),
    .DAT_I      (turbo9_wr_dat    ),
    .DAT_O      (gpo_port_0_rd_dat),
    .GPO_PORT_O (GPO_PORT_0_O     )
  );

  gpo_port I_gpo_port_1
  (
    .CLK_I      (CLK_I            ),
    .RST_I      (SOFT_RST_I       ),
    .WE_I       (gpo_port_1_wr_en ),
    .DAT_I      (turbo9_wr_dat    ),
    .DAT_O      (gpo_port_1_rd_dat),
    .GPO_PORT_O (GPO_PORT_1_O     )
  );

  gpo_port I_gpo_port_2
  (
    .CLK_I      (CLK_I            ),
    .RST_I      (SOFT_RST_I       ),
    .WE_I       (gpo_port_2_wr_en ),
    .DAT_I      (turbo9_wr_dat    ),
    .DAT_O      (gpo_port_2_rd_dat),
    .GPO_PORT_O (GPO_PORT_2_O     )
  );

  gpo_port I_gpo_port_3
  (
    .CLK_I      (CLK_I            ),
    .RST_I      (SOFT_RST_I       ),
    .WE_I       (gpo_port_3_wr_en ),
    .DAT_I      (turbo9_wr_dat    ),
    .DAT_O      (gpo_port_3_rd_dat),
    .GPO_PORT_O (GPO_PORT_3_O     )
  );

  gpo_port I_gpo_port_4
  (
    .CLK_I      (CLK_I            ),
    .RST_I      (SOFT_RST_I       ),
    .WE_I       (gpo_port_4_wr_en ),
    .DAT_I      (turbo9_wr_dat    ),
    .DAT_O      (gpo_port_4_rd_dat),
    .GPO_PORT_O (GPO_PORT_4_O     )
  );

  gpo_port I_gpo_port_5
  (
    .CLK_I      (CLK_I            ),
    .RST_I      (SOFT_RST_I       ),
    .WE_I       (gpo_port_5_wr_en ),
    .DAT_I      (turbo9_wr_dat    ),
    .DAT_O      (gpo_port_5_rd_dat),
    .GPO_PORT_O (GPO_PORT_5_O     )
  );


  // UART
  t6551 I_t6551
  (
    // Inputs: Clock & Reset
    .RST_I            (SOFT_RST_I         ),
    .CLK_I            (CLK_I              ),

    // Inputs
    .TX_DATA_I        (turbo9_wr_dat      ),
    .TX_DATA_WR_EN_I  (acia_data_wr_en    ),
    .RXD_PIN_I        (RXD_PIN_I          ),
    .RX_DATA_RD_EN_I  (acia_data_rd_en    ),

    // Outputs
    .TXD_PIN_O        (TXD_PIN_O          ),
    .RX_DATA_O        (acia_data_rd_dat   ),
    .STATUS_DATA_O    (acia_status_rd_dat )
  );

  // Clock Counter & RTI
  rti_counter I_rti_counter
  (
    // Inputs: Clock & Reset
    .RST_I        (SOFT_RST_I        ),
    .CLK_I        (CLK_I             ),

    // Inputs
    .DATA_I       (turbo9_wr_dat     ),
    .CTRL_WR_EN_I (rti_cnt_ctrl_wr_en),
    .CNT_RD_MSB_I (rti_cnt_rd_msb    ),

    // Outputs
    .CTRL_DATA_O  (rti_cnt_ctrl_dat  ),
    .CNT_DATA_O   (rti_cnt_rd_dat    ),
    .IRQ_O        (rti_cnt_irq       )
  );


  // Read Data Muxes & Enables
  always @* begin
    // Defaults
    turbo9_rd_dat   = 8'h00;
    acia_data_rd_en = 1'b0;
    rti_cnt_rd_msb  = 1'b0;
    //
    case (turbo9_adr_reg[15:8])
      //
      8'hFF: begin
        case (turbo9_adr_reg[7:0])
          /////////// FFFF - FF20 : ROM / RAM
          default: turbo9_rd_dat = mem_rd_dat;
          /////////// FF1F - FF00 : I/O Space
          8'h1F:   turbo9_rd_dat = gpi_port_0_rd_dat;
          8'h1E:   turbo9_rd_dat = gpi_port_1_rd_dat;
          8'h1D:   turbo9_rd_dat = gpi_port_2_rd_dat;
          8'h1C:   turbo9_rd_dat = gpi_port_3_rd_dat;
          8'h1B:   turbo9_rd_dat = gpi_port_4_rd_dat;
          8'h1A:   turbo9_rd_dat = gpi_port_5_rd_dat;
          8'h19,
          8'h18:   turbo9_rd_dat = 8'h00; // Reserved
          8'h17:   turbo9_rd_dat = gpo_port_0_rd_dat;
          8'h16:   turbo9_rd_dat = gpo_port_1_rd_dat;
          8'h15:   turbo9_rd_dat = gpo_port_2_rd_dat;
          8'h14:   turbo9_rd_dat = gpo_port_3_rd_dat;
          8'h13:   turbo9_rd_dat = gpo_port_4_rd_dat;
          8'h12:   turbo9_rd_dat = gpo_port_5_rd_dat;
          8'h11,
          8'h10,
          8'h0F,
          8'h0E,
          8'h0D,
          8'h0C:   turbo9_rd_dat = 8'h00; // Reserved
          8'h0B:   turbo9_rd_dat = acia_status_rd_dat;
          8'h0A: begin
            turbo9_rd_dat   = acia_data_rd_dat;
            acia_data_rd_en = turbo9_re_en_reg;
          end
          8'h09,
          8'h08,
          8'h07:   turbo9_rd_dat = 8'h00; // Reserved
          8'h06:   turbo9_rd_dat = rti_cnt_ctrl_dat;
          8'h05:   turbo9_rd_dat = rti_cnt_rd_dat[ 7: 0];
          8'h04:   turbo9_rd_dat = rti_cnt_rd_dat[15: 8];
          8'h03:   turbo9_rd_dat = rti_cnt_rd_dat[23:16];
          8'h02: begin
            turbo9_rd_dat  = rti_cnt_rd_dat[31:24];
            rti_cnt_rd_msb = turbo9_re_en_reg;
          end
          8'h01:   turbo9_rd_dat = 8'h00; // Reserved
          8'h00:   turbo9_rd_dat = soc_cfg_rd_dat;
        endcase
      end
      //
      8'hFE,
      8'hFD,
      8'hFC: begin
        /////////// FEFF - FC00 : ROM / RAM
        turbo9_rd_dat = mem_rd_dat;
      end
      //
      default: begin
        /////////// FBFF - 0000 : RAM
        turbo9_rd_dat = ram_rd_dat;
      end
      //
    endcase
  end


/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                             ASSIGN OUTPUTS
/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////

endmodule
