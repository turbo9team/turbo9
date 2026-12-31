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
// Description: Target independent SoC top level for
// the Turbo9S (16-bit aligned bus)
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
  // I/O Space: FF09 - FF00
  //
  // FF09         ROM_ENABLE        (read)  /  ROM_ENABLE   (write)
  // FF08         RTI_CNT_CTRL      (read)  /  RTI_CNT_CTRL (write)
  // FF04 : FF07  RTI_CNT[31:0]     (read, FF04 latches FF05-FF07)
  // FF03         ACIA_STATUS       (read)
  // FF02         ACIA_RX_DATA      (read)  /  ACIA_TX_DATA (write)
  // FF01         GPI PORT          (read)
  // FF00         GPO PORT          (read)  /  GPO_PORT    (write)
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
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                                MODULE
/////////////////////////////////////////////////////////////////////////////
`include "turbo9_rtl_config.vh"

module soc_top_s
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
  input   [7:0]  GPI_PORT_I,

  // Outputs
  output         TXD_PIN_O,
  output   [7:0] GPO_PORT_O
);

/////////////////////////////////////////////////////////////////////////////
//                             INTERNAL SIGNALS
/////////////////////////////////////////////////////////////////////////////

localparam WORD_RAM_ADDR_WIDTH = TURBO9_SOC_RAM_ADDR_WIDTH-1;
localparam WORD_ROM_ADDR_WIDTH = TURBO9_SOC_ROM_ADDR_WIDTH-1;

wire  [4:0] turbo9_tgd_o;
reg   [4:0] turbo9_tgd_reg;
localparam  turbo9_tgd_rst = 5'b00000;

wire [15:0] turbo9_adr;
reg  [15:0] turbo9_adr_reg;
localparam  turbo9_adr_rst = 16'h0000;

wire  [1:0] turbo9_sel;

wire [15:0] turbo9_wr_dat;
reg  [15:0] turbo9_rd_dat;

wire        turbo9_stb;
reg         turbo9_stb_reg;
localparam  turbo9_stb_rst = 1'b0;
wire        turbo9_ack = turbo9_stb_reg;
wire        turbo9_we;

wire  [1:0] turbo9_we_sel = { turbo9_we,  turbo9_we} & turbo9_sel[1:0] & {turbo9_stb, turbo9_stb};
wire  [1:0] turbo9_re_sel = {~turbo9_we, ~turbo9_we} & turbo9_sel[1:0] & {turbo9_stb, turbo9_stb};
reg   [1:0] turbo9_re_sel_reg;
localparam  turbo9_re_sel_rst = 2'b00;

wire  [7:0] acia_data_rd_dat;
wire  [7:0] acia_status_rd_dat;

reg         acia_data_wr_en;
reg         acia_data_rd_en;

reg         rti_cnt_ctrl_wr_en;
reg         rti_cnt_rd_msb;
wire  [7:0] rti_cnt_ctrl_dat;

reg         rom_enable_we;
reg         rom_enable_reg;
localparam  rom_enable_rst = 1'b1;

wire        mem_clk;
reg   [1:0] ram_we;
wire [15:0] ram_rd_dat;
wire [15:0] rom_rd_dat;
wire [15:0] mem_rd_dat = (rom_enable_reg) ? rom_rd_dat : ram_rd_dat;

reg         gpo_port_we;
wire  [7:0] gpo_port_rd_dat;
wire  [7:0] gpi_port_rd_dat;

wire [31:0] rti_cnt_rd_dat;
wire        rti_cnt_irq;


/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                                REGISTERS
/////////////////////////////////////////////////////////////////////////////

  turbo9_s
  #(
    .TURBO9_CPU_WB_PIPELINE_REG (TURBO9_CPU_WB_PIPELINE_REG), // CPU WB Pipeline Registers: True=1, False=0
    .TURBO9_CPU_QUEUE_SIZE      (TURBO9_CPU_QUEUE_SIZE) // CPU Fetch Queue Size: 6=Default, 4=Min, 7=Max
  )
  I_turbo9_s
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
    .SEL_O   (turbo9_sel),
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
      turbo9_adr_reg    <= turbo9_adr_rst;
      turbo9_tgd_reg    <= turbo9_tgd_rst;
      turbo9_re_sel_reg <= turbo9_re_sel_rst;
      turbo9_stb_reg    <= turbo9_stb_rst;
    end else begin
      turbo9_adr_reg    <= turbo9_adr;
      turbo9_tgd_reg    <= turbo9_tgd_o;
      turbo9_re_sel_reg <= turbo9_re_sel;
      turbo9_stb_reg    <= turbo9_stb;
    end
  end
  //
  end else begin: gen_soc_no_pipeline_reg
  //
  assign mem_clk = ~CLK_I;
  //
  always @* begin
    turbo9_adr_reg    = turbo9_adr;
    turbo9_tgd_reg    = turbo9_tgd_o;
    turbo9_re_sel_reg = turbo9_re_sel;
    turbo9_stb_reg    = turbo9_stb;
  end
  //
  end
endgenerate


  // Write Enables
  always @* begin
    // Defaults
    ram_we = 2'b00;
    rom_enable_we = 1'b0; 
    gpo_port_we = 1'b0;
    acia_data_wr_en = 1'b0;
    rti_cnt_ctrl_wr_en = 1'b0;
    //
    case (turbo9_adr[15:8])
      //
      8'hFF: begin
        case (turbo9_adr[7:0])            
          /////////// FFFF - FF0A : RAM
          default: ram_we[1:0]                         = turbo9_we_sel[1:0];
          /////////// FF09 - FF00 : I/O Space
          8'h08:   {rti_cnt_ctrl_wr_en, rom_enable_we} = turbo9_we_sel[1:0];
          8'h02:   acia_data_wr_en                     = turbo9_we_sel[1];
          8'h00:   gpo_port_we                         = turbo9_we_sel[1];
        endcase
      end
      //
      default: begin
        /////////// FEFF - 0000 : RAM
        ram_we[1:0] = turbo9_we_sel[1:0];
      end
      //
    endcase
  end


  // RAM
  syncram
  #(
    .RAM_BYTE_WIDTH (2),
    .RAM_ADDR_WIDTH (WORD_RAM_ADDR_WIDTH)    // RAM Address Width: word address excludes byte lane bit
  )
  I_syncram
  (
    .CLK_I  (mem_clk),
    .WE_I   (ram_we),
    .ADR_I  (turbo9_adr[TURBO9_SOC_RAM_ADDR_WIDTH-1:1]),
    .DAT_I  (turbo9_wr_dat),
    .DAT_O  (ram_rd_dat)
  );


  // ROM
  syncrom
  #(
    .ROM_BYTE_WIDTH (2),
    .ROM_ADDR_WIDTH (WORD_ROM_ADDR_WIDTH),    // ROM Address Width: word address excludes byte lane bit
    .ROM_INIT_FILE  ("turbo9_boot_16bit.hex") // ROM Init File: Turbo9 Bootloader
  )
  I_syncrom
  (
    .CLK_I  (mem_clk),
    .ADR_I  (turbo9_adr[TURBO9_SOC_ROM_ADDR_WIDTH-1:1]),
    .DAT_O  (rom_rd_dat)
  );


  //ROM Enable Register
`ifdef TURBO9_RTL_SYNC_RESET
  always @(posedge CLK_I) begin
`else
  always @(posedge CLK_I, posedge HARD_RST_I) begin
`endif
    if (HARD_RST_I) begin
      rom_enable_reg <= rom_enable_rst;
    end else if (rom_enable_we) begin
      rom_enable_reg <= turbo9_wr_dat[0];
    end
  end


  // Output Port
  gpo_port I_gpo_port
  (
    .CLK_I      (CLK_I),
    .RST_I      (SOFT_RST_I),
    .WE_I       (gpo_port_we         ),
    .DAT_I      (turbo9_wr_dat[15:8] ),
    .DAT_O      (gpo_port_rd_dat     ),
    .GPO_PORT_O (GPO_PORT_O          )
  );

  // Input Port
  gpi_port I_gpi_port
  (
    .CLK_I       (CLK_I           ),
    .GPI_PORT_I  (GPI_PORT_I      ),
    .DAT_O       (gpi_port_rd_dat )
  );



  // UART
  t6551 I_t6551
  (
    // Inputs: Clock & Reset
    .RST_I            (SOFT_RST_I         ),
    .CLK_I            (CLK_I              ),

    // Inputs
    .TX_DATA_I        (turbo9_wr_dat[15:8]),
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
    .RST_I        (SOFT_RST_I         ),
    .CLK_I        (CLK_I              ),

    // Inputs
    .DATA_I       (turbo9_wr_dat[15:8]),
    .CTRL_WR_EN_I (rti_cnt_ctrl_wr_en ),
    .CNT_RD_MSB_I (rti_cnt_rd_msb     ),

    // Outputs
    .CTRL_DATA_O  (rti_cnt_ctrl_dat   ),
    .CNT_DATA_O   (rti_cnt_rd_dat     ),
    .IRQ_O        (rti_cnt_irq        )
  );


  // Read Data Muxes & Enables
  always @* begin
    // Defaults
    turbo9_rd_dat   = 16'h0000;
    acia_data_rd_en = 1'b0;
    rti_cnt_rd_msb  = 1'b0;
    //
    case (turbo9_adr_reg[15:8])
      //
      8'hFF: begin
        case (turbo9_adr_reg[7:0])
          /////////// FFFF - FF0A : ROM / RAM
          default: turbo9_rd_dat = mem_rd_dat;
          /////////// FF09 - FF00 : I/O Space
          4'h8:    turbo9_rd_dat = {rti_cnt_ctrl_dat, {7'd0, rom_enable_reg}};
          4'h6:    turbo9_rd_dat = rti_cnt_rd_dat[15: 0];
          4'h4: begin
            turbo9_rd_dat  = rti_cnt_rd_dat[31:16];
            rti_cnt_rd_msb = turbo9_re_sel_reg[1];
          end
          4'h2: begin
            turbo9_rd_dat   = {acia_data_rd_dat,  acia_status_rd_dat};
            acia_data_rd_en = turbo9_re_sel_reg[1];
          end
          4'h0:    turbo9_rd_dat = {gpo_port_rd_dat, gpi_port_rd_dat};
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
