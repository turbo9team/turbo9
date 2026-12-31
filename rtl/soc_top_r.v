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
// the Turbo9R (16-bit non-aligned bus). Memory map matches soc_top_s; each
// byte lane has its own 8-bit RAM and ROM.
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
// 12.07.2026 - Kevin Phillipson
//   Rebuilt from soc_top_s: boot ROM, HARD/SOFT reset, syncram/syncrom lanes
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                                MODULE
/////////////////////////////////////////////////////////////////////////////
`include "turbo9_rtl_config.vh"

module soc_top_r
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

////////////////////////////////////////////////////////////// Even Byte Lane
//
wire  [4:0] even_turbo9_tgd_o;
reg   [4:0] even_turbo9_tgd_reg;
localparam  even_turbo9_tgd_rst = 5'b00000;

wire [15:0] even_turbo9_adr;
reg  [15:0] even_turbo9_adr_reg;
localparam  even_turbo9_adr_rst = 16'h0000;

wire  [7:0] even_turbo9_wr_dat;
reg   [7:0] even_turbo9_rd_dat;

wire        even_turbo9_stb;
reg         even_turbo9_stb_reg;
localparam  even_turbo9_stb_rst = 1'b0;
wire        even_turbo9_ack = even_turbo9_stb_reg;
wire        even_turbo9_we;

wire        even_turbo9_we_en = even_turbo9_we  & even_turbo9_stb;
wire        even_turbo9_re_en = ~even_turbo9_we & even_turbo9_stb;
reg         even_turbo9_re_en_reg;
localparam  even_turbo9_re_en_rst = 1'b0;

////////////////////////////////////////////////////////////// Odd Byte Lane
//
wire [15:0] odd_turbo9_adr;
reg  [15:0] odd_turbo9_adr_reg;
localparam  odd_turbo9_adr_rst = 16'h0000;

wire  [7:0] odd_turbo9_wr_dat;
reg   [7:0] odd_turbo9_rd_dat;

wire        odd_turbo9_stb;
reg         odd_turbo9_stb_reg;
localparam  odd_turbo9_stb_rst = 1'b0;
wire        odd_turbo9_ack = odd_turbo9_stb_reg;
wire        odd_turbo9_we;

wire        odd_turbo9_we_en = odd_turbo9_we & odd_turbo9_stb;

////////////////////////////////////////////////////////////// Peripherals
//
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

reg         even_ram_we;
wire  [7:0] even_ram_rd_dat;
wire  [7:0] even_rom_rd_dat;
wire  [7:0] even_mem_rd_dat = (rom_enable_reg) ? even_rom_rd_dat : even_ram_rd_dat;

reg         odd_ram_we;
wire  [7:0] odd_ram_rd_dat;
wire  [7:0] odd_rom_rd_dat;
wire  [7:0] odd_mem_rd_dat  = (rom_enable_reg) ? odd_rom_rd_dat  : odd_ram_rd_dat;

reg         gpo_port_we;
wire  [7:0] gpo_port_rd_dat;
wire  [7:0] gpi_port_rd_dat;

wire [31:0] rti_cnt_rd_dat;
wire        rti_cnt_irq;


/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                                REGISTERS
/////////////////////////////////////////////////////////////////////////////

  turbo9_r
  #(
    .TURBO9_CPU_WB_PIPELINE_REG (TURBO9_CPU_WB_PIPELINE_REG), // CPU WB Pipeline Registers: True=1, False=0
    .TURBO9_CPU_QUEUE_SIZE      (TURBO9_CPU_QUEUE_SIZE) // CPU Fetch Queue Size: 6=Default, 4=Min, 7=Max
  )
  I_turbo9_r
  (
    // Inputs: Clock & Reset
    .RST_I  (SOFT_RST_I),
    .CLK_I  (CLK_I),

    // Inputs: Interrupts (IRQ from the RTI counter, FIRQ/NMI tied off)
    .IRQ_I  (rti_cnt_irq),
    .FIRQ_I (1'b0),
    .NMI_I  (1'b0),

    // Wishbone Interface (Even bytes)
    .EVEN_TGD_I   (even_turbo9_tgd_reg),
    .EVEN_TGD_O   (even_turbo9_tgd_o  ),
    .EVEN_DAT_I   (even_turbo9_rd_dat ),
    .EVEN_ACK_I   (even_turbo9_ack    ),
    .EVEN_STALL_I (1'b0               ),
    .EVEN_ADR_O   (even_turbo9_adr    ),
    .EVEN_DAT_O   (even_turbo9_wr_dat ),
    .EVEN_WE_O    (even_turbo9_we     ),
    .EVEN_STB_O   (even_turbo9_stb    ),
    .EVEN_CYC_O   (                   ),

    // Wishbone Interface (Odd bytes)
    .ODD_DAT_I    (odd_turbo9_rd_dat  ),
    .ODD_ACK_I    (odd_turbo9_ack     ),
    .ODD_STALL_I  (1'b0               ),
    .ODD_ADR_O    (odd_turbo9_adr     ),
    .ODD_DAT_O    (odd_turbo9_wr_dat  ),
    .ODD_WE_O     (odd_turbo9_we      ),
    .ODD_STB_O    (odd_turbo9_stb     ),
    .ODD_CYC_O    (                   )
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
      even_turbo9_adr_reg   <= even_turbo9_adr_rst;
      even_turbo9_tgd_reg   <= even_turbo9_tgd_rst;
      even_turbo9_re_en_reg <= even_turbo9_re_en_rst;
      even_turbo9_stb_reg   <= even_turbo9_stb_rst;
      odd_turbo9_adr_reg    <= odd_turbo9_adr_rst;
      odd_turbo9_stb_reg    <= odd_turbo9_stb_rst;
    end else begin
      even_turbo9_adr_reg   <= even_turbo9_adr;
      even_turbo9_tgd_reg   <= even_turbo9_tgd_o;
      even_turbo9_re_en_reg <= even_turbo9_re_en;
      even_turbo9_stb_reg   <= even_turbo9_stb;
      odd_turbo9_adr_reg    <= odd_turbo9_adr;
      odd_turbo9_stb_reg    <= odd_turbo9_stb;
    end
  end
  //
  end else begin: gen_soc_no_pipeline_reg
  //
  assign mem_clk = ~CLK_I;
  //
  always @* begin
    even_turbo9_adr_reg   = even_turbo9_adr;
    even_turbo9_tgd_reg   = even_turbo9_tgd_o;
    even_turbo9_re_en_reg = even_turbo9_re_en;
    even_turbo9_stb_reg   = even_turbo9_stb;
    odd_turbo9_adr_reg    = odd_turbo9_adr;
    odd_turbo9_stb_reg    = odd_turbo9_stb;
  end
  //
  end
endgenerate


  // Write Enables (Even Bytes)
  always @* begin
    // Defaults
    even_ram_we = 1'b0;
    gpo_port_we = 1'b0;
    acia_data_wr_en = 1'b0;
    rti_cnt_ctrl_wr_en = 1'b0;
    //
    case (even_turbo9_adr[15:8])
      //
      8'hFF: begin
        case (even_turbo9_adr[7:0])
          /////////// FFFF - FF0A : RAM
          default: even_ram_we        = even_turbo9_we_en;
          /////////// FF09 - FF00 : I/O Space
          8'h08:   rti_cnt_ctrl_wr_en = even_turbo9_we_en;
          8'h02:   acia_data_wr_en    = even_turbo9_we_en;
          8'h00:   gpo_port_we        = even_turbo9_we_en;
        endcase
      end
      //
      default: begin
        /////////// FEFF - 0000 : RAM
        even_ram_we = even_turbo9_we_en;
      end
      //
    endcase
  end

  // Write Enables (Odd Bytes)
  always @* begin
    // Defaults
    odd_ram_we = 1'b0;
    rom_enable_we = 1'b0;
    //
    case (odd_turbo9_adr[15:8])
      //
      8'hFF: begin
        case (odd_turbo9_adr[7:0])
          /////////// FFFF - FF0A : RAM
          default: odd_ram_we    = odd_turbo9_we_en;
          /////////// FF09 - FF00 : I/O Space
          8'h09:   rom_enable_we = odd_turbo9_we_en;
          8'h03,
          8'h01:   ; // odd half of ACIA / GPO words, dropped like soc_top_s
        endcase
      end
      //
      default: begin
        /////////// FEFF - 0000 : RAM
        odd_ram_we = odd_turbo9_we_en;
      end
      //
    endcase
  end


  ////////////////////////////////////////////////////////////// Even Byte Lane
  //
  // RAM
  syncram
  #(
    .RAM_BYTE_WIDTH (1),
    .RAM_ADDR_WIDTH (WORD_RAM_ADDR_WIDTH)    // RAM Address Width: word address excludes byte lane bit
  )
  I_even_syncram
  (
    .CLK_I  (mem_clk),
    .WE_I   (even_ram_we),
    .ADR_I  (even_turbo9_adr[TURBO9_SOC_RAM_ADDR_WIDTH-1:1]),
    .DAT_I  (even_turbo9_wr_dat),
    .DAT_O  (even_ram_rd_dat)
  );

  // ROM
  syncrom
  #(
    .ROM_BYTE_WIDTH (1),
    .ROM_ADDR_WIDTH (WORD_ROM_ADDR_WIDTH),    // ROM Address Width: word address excludes byte lane bit
    .ROM_INIT_FILE  ("turbo9_boot_even.hex")  // ROM Init File: Turbo9 Bootloader, even bytes
  )
  I_even_syncrom
  (
    .CLK_I  (mem_clk),
    .ADR_I  (even_turbo9_adr[TURBO9_SOC_ROM_ADDR_WIDTH-1:1]),
    .DAT_O  (even_rom_rd_dat)
  );


  ////////////////////////////////////////////////////////////// Odd Byte Lane
  //
  // RAM
  syncram
  #(
    .RAM_BYTE_WIDTH (1),
    .RAM_ADDR_WIDTH (WORD_RAM_ADDR_WIDTH)    // RAM Address Width: word address excludes byte lane bit
  )
  I_odd_syncram
  (
    .CLK_I  (mem_clk),
    .WE_I   (odd_ram_we),
    .ADR_I  (odd_turbo9_adr[TURBO9_SOC_RAM_ADDR_WIDTH-1:1]),
    .DAT_I  (odd_turbo9_wr_dat),
    .DAT_O  (odd_ram_rd_dat)
  );

  // ROM
  syncrom
  #(
    .ROM_BYTE_WIDTH (1),
    .ROM_ADDR_WIDTH (WORD_ROM_ADDR_WIDTH),    // ROM Address Width: word address excludes byte lane bit
    .ROM_INIT_FILE  ("turbo9_boot_odd.hex")   // ROM Init File: Turbo9 Bootloader, odd bytes
  )
  I_odd_syncrom
  (
    .CLK_I  (mem_clk),
    .ADR_I  (odd_turbo9_adr[TURBO9_SOC_ROM_ADDR_WIDTH-1:1]),
    .DAT_O  (odd_rom_rd_dat)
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
      rom_enable_reg <= odd_turbo9_wr_dat[0];
    end
  end


  // Output Port
  gpo_port I_gpo_port
  (
    .CLK_I      (CLK_I),
    .RST_I      (SOFT_RST_I),
    .WE_I       (gpo_port_we        ),
    .DAT_I      (even_turbo9_wr_dat ),
    .DAT_O      (gpo_port_rd_dat    ),
    .GPO_PORT_O (GPO_PORT_O         )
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
    .TX_DATA_I        (even_turbo9_wr_dat ),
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
    .DATA_I       (even_turbo9_wr_dat),
    .CTRL_WR_EN_I (rti_cnt_ctrl_wr_en),
    .CNT_RD_MSB_I (rti_cnt_rd_msb    ),

    // Outputs
    .CTRL_DATA_O  (rti_cnt_ctrl_dat  ),
    .CNT_DATA_O   (rti_cnt_rd_dat    ),
    .IRQ_O        (rti_cnt_irq       )
  );


  // Read Data Mux & Enables (Even Bytes)
  always @* begin
    // Defaults
    even_turbo9_rd_dat = 8'h00;
    acia_data_rd_en    = 1'b0;
    rti_cnt_rd_msb     = 1'b0;
    //
    case (even_turbo9_adr_reg[15:8])
      //
      8'hFF: begin
        case (even_turbo9_adr_reg[7:0])
          /////////// FFFF - FF0A : ROM / RAM
          default: even_turbo9_rd_dat = even_mem_rd_dat;
          /////////// FF09 - FF00 : I/O Space
          8'h08:   even_turbo9_rd_dat = rti_cnt_ctrl_dat;
          8'h06:   even_turbo9_rd_dat = rti_cnt_rd_dat[15: 8];
          8'h04: begin
            even_turbo9_rd_dat = rti_cnt_rd_dat[31:24];
            rti_cnt_rd_msb     = even_turbo9_re_en_reg;
          end
          8'h02: begin
            even_turbo9_rd_dat = acia_data_rd_dat;
            acia_data_rd_en    = even_turbo9_re_en_reg;
          end
          8'h00:   even_turbo9_rd_dat = gpo_port_rd_dat;
        endcase
      end
      //
      8'hFE,
      8'hFD,
      8'hFC: begin
        /////////// FEFF - FC00 : ROM / RAM
        even_turbo9_rd_dat = even_mem_rd_dat;
      end
      //
      default: begin
        /////////// FBFF - 0000 : RAM
        even_turbo9_rd_dat = even_ram_rd_dat;
      end
      //
    endcase
  end

  // Read Data Mux (Odd Bytes)
  always @* begin
    // Defaults
    odd_turbo9_rd_dat = 8'h00;
    //
    case (odd_turbo9_adr_reg[15:8])
      //
      8'hFF: begin
        case (odd_turbo9_adr_reg[7:0])
          /////////// FFFF - FF0A : ROM / RAM
          default: odd_turbo9_rd_dat = odd_mem_rd_dat;
          /////////// FF09 - FF00 : I/O Space
          8'h09:   odd_turbo9_rd_dat = {7'd0, rom_enable_reg};
          8'h07:   odd_turbo9_rd_dat = rti_cnt_rd_dat[ 7: 0];
          8'h05:   odd_turbo9_rd_dat = rti_cnt_rd_dat[23:16];
          8'h03:   odd_turbo9_rd_dat = acia_status_rd_dat;
          8'h01:   odd_turbo9_rd_dat = gpi_port_rd_dat;
        endcase
      end
      //
      8'hFE,
      8'hFD,
      8'hFC: begin
        /////////// FEFF - FC00 : ROM / RAM
        odd_turbo9_rd_dat = odd_mem_rd_dat;
      end
      //
      default: begin
        /////////// FBFF - 0000 : RAM
        odd_turbo9_rd_dat = odd_ram_rd_dat;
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
