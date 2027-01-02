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
// Description: Target independent SoC top level for the Turbo9GTR (separate
// 16-bit non-aligned program and data buses). Built from soc_top_r: the data
// bus (DMEM) keeps its memory map and I/O; the program bus (PMEM) reads the
// second port of the same lane RAMs and boot ROMs, with no I/O.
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
// 12.07.2026 - Kevin Phillipson
//   Rebuilt from soc_top_r: boot ROM, HARD/SOFT reset, syncram_dp/syncrom_dp
//   lanes
// 01.01.2027 - Kevin Phillipson
//   32 byte I/O block, six GPI and six GPO ports, every write goes to RAM
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                                MODULE
/////////////////////////////////////////////////////////////////////////////
`include "turbo9_rtl_config.vh"

module soc_top_gtr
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

localparam WORD_RAM_ADDR_WIDTH = TURBO9_SOC_RAM_ADDR_WIDTH-1;
localparam WORD_ROM_ADDR_WIDTH = TURBO9_SOC_ROM_ADDR_WIDTH-1;

////////////////////////////////////////////////////////////// Data Bus, Even Byte Lane
//
wire  [4:0] dmem_even_turbo9_tgd_o;
reg   [4:0] dmem_even_turbo9_tgd_reg;
localparam  dmem_even_turbo9_tgd_rst = 5'b00000;

wire [15:0] dmem_even_turbo9_adr;
reg  [15:0] dmem_even_turbo9_adr_reg;
localparam  dmem_even_turbo9_adr_rst = 16'h0000;

wire  [7:0] dmem_even_turbo9_wr_dat;
reg   [7:0] dmem_even_turbo9_rd_dat;

wire        dmem_even_turbo9_stb;
reg         dmem_even_turbo9_stb_reg;
localparam  dmem_even_turbo9_stb_rst = 1'b0;
wire        dmem_even_turbo9_ack = dmem_even_turbo9_stb_reg;
wire        dmem_even_turbo9_we;

wire        dmem_even_turbo9_we_en = dmem_even_turbo9_we  & dmem_even_turbo9_stb;
wire        dmem_even_turbo9_re_en = ~dmem_even_turbo9_we & dmem_even_turbo9_stb;
reg         dmem_even_turbo9_re_en_reg;
localparam  dmem_even_turbo9_re_en_rst = 1'b0;

////////////////////////////////////////////////////////////// Data Bus, Odd Byte Lane
//
wire [15:0] dmem_odd_turbo9_adr;
reg  [15:0] dmem_odd_turbo9_adr_reg;
localparam  dmem_odd_turbo9_adr_rst = 16'h0000;

wire  [7:0] dmem_odd_turbo9_wr_dat;
reg   [7:0] dmem_odd_turbo9_rd_dat;

wire        dmem_odd_turbo9_stb;
reg         dmem_odd_turbo9_stb_reg;
localparam  dmem_odd_turbo9_stb_rst = 1'b0;
wire        dmem_odd_turbo9_ack = dmem_odd_turbo9_stb_reg;
wire        dmem_odd_turbo9_we;

wire        dmem_odd_turbo9_we_en = dmem_odd_turbo9_we & dmem_odd_turbo9_stb;

////////////////////////////////////////////////////////////// Program Bus, Even Byte Lane
//
wire  [4:0] pmem_even_turbo9_tgd_o;
reg   [4:0] pmem_even_turbo9_tgd_reg;
localparam  pmem_even_turbo9_tgd_rst = 5'b00000;

wire [15:0] pmem_even_turbo9_adr;
reg  [15:0] pmem_even_turbo9_adr_reg;
localparam  pmem_even_turbo9_adr_rst = 16'h0000;

reg   [7:0] pmem_even_turbo9_rd_dat;

wire        pmem_even_turbo9_stb;
reg         pmem_even_turbo9_stb_reg;
localparam  pmem_even_turbo9_stb_rst = 1'b0;
wire        pmem_even_turbo9_ack = pmem_even_turbo9_stb_reg;

////////////////////////////////////////////////////////////// Program Bus, Odd Byte Lane
//
wire [15:0] pmem_odd_turbo9_adr;
reg  [15:0] pmem_odd_turbo9_adr_reg;
localparam  pmem_odd_turbo9_adr_rst = 16'h0000;

reg   [7:0] pmem_odd_turbo9_rd_dat;

wire        pmem_odd_turbo9_stb;
reg         pmem_odd_turbo9_stb_reg;
localparam  pmem_odd_turbo9_stb_rst = 1'b0;
wire        pmem_odd_turbo9_ack = pmem_odd_turbo9_stb_reg;

////////////////////////////////////////////////////////////// Peripherals
//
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

wire        even_ram_we = dmem_even_turbo9_we_en; // no decode, every write goes to RAM
wire  [7:0] dmem_even_ram_rd_dat;
wire  [7:0] dmem_even_rom_rd_dat;
wire  [7:0] dmem_even_mem_rd_dat = (soc_cfg_rom_en_reg) ? dmem_even_rom_rd_dat : dmem_even_ram_rd_dat;
wire  [7:0] pmem_even_ram_rd_dat;
wire  [7:0] pmem_even_rom_rd_dat;
wire  [7:0] pmem_even_mem_rd_dat = (soc_cfg_rom_en_reg) ? pmem_even_rom_rd_dat : pmem_even_ram_rd_dat;

wire        odd_ram_we = dmem_odd_turbo9_we_en; // no decode, every write goes to RAM
wire  [7:0] dmem_odd_ram_rd_dat;
wire  [7:0] dmem_odd_rom_rd_dat;
wire  [7:0] dmem_odd_mem_rd_dat  = (soc_cfg_rom_en_reg) ? dmem_odd_rom_rd_dat  : dmem_odd_ram_rd_dat;
wire  [7:0] pmem_odd_ram_rd_dat;
wire  [7:0] pmem_odd_rom_rd_dat;
wire  [7:0] pmem_odd_mem_rd_dat  = (soc_cfg_rom_en_reg) ? pmem_odd_rom_rd_dat  : pmem_odd_ram_rd_dat;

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

  turbo9_gtr
  #(
    .TURBO9_CPU_WB_PIPELINE_REG (TURBO9_CPU_WB_PIPELINE_REG), // CPU WB Pipeline Registers: True=1, False=0
    .TURBO9_CPU_QUEUE_SIZE      (TURBO9_CPU_QUEUE_SIZE) // CPU Fetch Queue Size: 6=Default, 4=Min, 7=Max
  )
  I_turbo9_gtr
  (
    // Inputs: Clock & Reset
    .RST_I  (SOFT_RST_I),
    .CLK_I  (CLK_I),

    // Inputs: Interrupts (IRQ from the RTI counter, FIRQ/NMI tied off)
    .IRQ_I  (rti_cnt_irq),
    .FIRQ_I (1'b0),
    .NMI_I  (1'b0),

    // Program Memory Wishbone Interface (Even bytes)
    .PMEM_EVEN_TGD_I   (pmem_even_turbo9_tgd_reg),
    .PMEM_EVEN_TGD_O   (pmem_even_turbo9_tgd_o  ),
    .PMEM_EVEN_DAT_I   (pmem_even_turbo9_rd_dat ),
    .PMEM_EVEN_ACK_I   (pmem_even_turbo9_ack    ),
    .PMEM_EVEN_STALL_I (1'b0                    ),
    .PMEM_EVEN_ADR_O   (pmem_even_turbo9_adr    ),
    .PMEM_EVEN_DAT_O   (                        ),
    .PMEM_EVEN_WE_O    (                        ),
    .PMEM_EVEN_STB_O   (pmem_even_turbo9_stb    ),
    .PMEM_EVEN_CYC_O   (                        ),

    // Program Memory Wishbone Interface (Odd bytes)
    .PMEM_ODD_DAT_I    (pmem_odd_turbo9_rd_dat  ),
    .PMEM_ODD_ACK_I    (pmem_odd_turbo9_ack     ),
    .PMEM_ODD_STALL_I  (1'b0                    ),
    .PMEM_ODD_ADR_O    (pmem_odd_turbo9_adr     ),
    .PMEM_ODD_DAT_O    (                        ),
    .PMEM_ODD_WE_O     (                        ),
    .PMEM_ODD_STB_O    (pmem_odd_turbo9_stb     ),
    .PMEM_ODD_CYC_O    (                        ),

    // Data Memory Wishbone Interface (Even bytes)
    .DMEM_EVEN_TGD_I   (dmem_even_turbo9_tgd_reg),
    .DMEM_EVEN_TGD_O   (dmem_even_turbo9_tgd_o  ),
    .DMEM_EVEN_DAT_I   (dmem_even_turbo9_rd_dat ),
    .DMEM_EVEN_ACK_I   (dmem_even_turbo9_ack    ),
    .DMEM_EVEN_STALL_I (1'b0                    ),
    .DMEM_EVEN_ADR_O   (dmem_even_turbo9_adr    ),
    .DMEM_EVEN_DAT_O   (dmem_even_turbo9_wr_dat ),
    .DMEM_EVEN_WE_O    (dmem_even_turbo9_we     ),
    .DMEM_EVEN_STB_O   (dmem_even_turbo9_stb    ),
    .DMEM_EVEN_CYC_O   (                        ),

    // Data Memory Wishbone Interface (Odd bytes)
    .DMEM_ODD_DAT_I    (dmem_odd_turbo9_rd_dat  ),
    .DMEM_ODD_ACK_I    (dmem_odd_turbo9_ack     ),
    .DMEM_ODD_STALL_I  (1'b0                    ),
    .DMEM_ODD_ADR_O    (dmem_odd_turbo9_adr     ),
    .DMEM_ODD_DAT_O    (dmem_odd_turbo9_wr_dat  ),
    .DMEM_ODD_WE_O     (dmem_odd_turbo9_we      ),
    .DMEM_ODD_STB_O    (dmem_odd_turbo9_stb     ),
    .DMEM_ODD_CYC_O    (                        )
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
      dmem_even_turbo9_adr_reg   <= dmem_even_turbo9_adr_rst;
      dmem_even_turbo9_tgd_reg   <= dmem_even_turbo9_tgd_rst;
      dmem_even_turbo9_re_en_reg <= dmem_even_turbo9_re_en_rst;
      dmem_even_turbo9_stb_reg   <= dmem_even_turbo9_stb_rst;
      dmem_odd_turbo9_adr_reg    <= dmem_odd_turbo9_adr_rst;
      dmem_odd_turbo9_stb_reg    <= dmem_odd_turbo9_stb_rst;
      //
      pmem_even_turbo9_adr_reg   <= pmem_even_turbo9_adr_rst;
      pmem_even_turbo9_tgd_reg   <= pmem_even_turbo9_tgd_rst;
      pmem_even_turbo9_stb_reg   <= pmem_even_turbo9_stb_rst;
      pmem_odd_turbo9_adr_reg    <= pmem_odd_turbo9_adr_rst;
      pmem_odd_turbo9_stb_reg    <= pmem_odd_turbo9_stb_rst;
    end else begin
      dmem_even_turbo9_adr_reg   <= dmem_even_turbo9_adr;
      dmem_even_turbo9_tgd_reg   <= dmem_even_turbo9_tgd_o;
      dmem_even_turbo9_re_en_reg <= dmem_even_turbo9_re_en;
      dmem_even_turbo9_stb_reg   <= dmem_even_turbo9_stb;
      dmem_odd_turbo9_adr_reg    <= dmem_odd_turbo9_adr;
      dmem_odd_turbo9_stb_reg    <= dmem_odd_turbo9_stb;
      //
      pmem_even_turbo9_adr_reg   <= pmem_even_turbo9_adr;
      pmem_even_turbo9_tgd_reg   <= pmem_even_turbo9_tgd_o;
      pmem_even_turbo9_stb_reg   <= pmem_even_turbo9_stb;
      pmem_odd_turbo9_adr_reg    <= pmem_odd_turbo9_adr;
      pmem_odd_turbo9_stb_reg    <= pmem_odd_turbo9_stb;
    end
  end
  //
  end else begin: gen_soc_no_pipeline_reg
  //
  assign mem_clk = ~CLK_I;
  //
  always @* begin
    dmem_even_turbo9_adr_reg   = dmem_even_turbo9_adr;
    dmem_even_turbo9_tgd_reg   = dmem_even_turbo9_tgd_o;
    dmem_even_turbo9_re_en_reg = dmem_even_turbo9_re_en;
    dmem_even_turbo9_stb_reg   = dmem_even_turbo9_stb;
    dmem_odd_turbo9_adr_reg    = dmem_odd_turbo9_adr;
    dmem_odd_turbo9_stb_reg    = dmem_odd_turbo9_stb;
    //
    pmem_even_turbo9_adr_reg   = pmem_even_turbo9_adr;
    pmem_even_turbo9_tgd_reg   = pmem_even_turbo9_tgd_o;
    pmem_even_turbo9_stb_reg   = pmem_even_turbo9_stb;
    pmem_odd_turbo9_adr_reg    = pmem_odd_turbo9_adr;
    pmem_odd_turbo9_stb_reg    = pmem_odd_turbo9_stb;
  end
  //
  end
endgenerate


  // Write Enables (Even Bytes)
  always @* begin
    // Defaults
    gpo_port_1_wr_en   = 1'b0;
    gpo_port_3_wr_en   = 1'b0;
    gpo_port_5_wr_en   = 1'b0;
    acia_data_wr_en    = 1'b0;
    rti_cnt_ctrl_wr_en = 1'b0;
    soc_cfg_wr_en      = 1'b0;
    //
    case (dmem_even_turbo9_adr)
      /////////// FF1F - FF00 : I/O Space
      16'hFF16: gpo_port_1_wr_en   = dmem_even_turbo9_we_en;
      16'hFF14: gpo_port_3_wr_en   = dmem_even_turbo9_we_en;
      16'hFF12: gpo_port_5_wr_en   = dmem_even_turbo9_we_en;
      16'hFF0A: acia_data_wr_en    = dmem_even_turbo9_we_en;
      16'hFF06: rti_cnt_ctrl_wr_en = dmem_even_turbo9_we_en;
      16'hFF00: soc_cfg_wr_en      = dmem_even_turbo9_we_en;
      default: ;
    endcase
  end

  // Write Enables (Odd Bytes)
  always @* begin
    // Defaults
    gpo_port_0_wr_en = 1'b0;
    gpo_port_2_wr_en = 1'b0;
    gpo_port_4_wr_en = 1'b0;
    //
    case (dmem_odd_turbo9_adr)
      /////////// FF1F - FF00 : I/O Space
      16'hFF17: gpo_port_0_wr_en = dmem_odd_turbo9_we_en;
      16'hFF15: gpo_port_2_wr_en = dmem_odd_turbo9_we_en;
      16'hFF13: gpo_port_4_wr_en = dmem_odd_turbo9_we_en;
      default: ;
    endcase
  end


  ////////////////////////////////////////////////////////////// Even Byte Lane
  //
  // RAM (port A: data bus, port B: program bus)
  syncram_dp
  #(
    .RAM_BYTE_WIDTH (1),
    .RAM_ADDR_WIDTH (WORD_RAM_ADDR_WIDTH)    // RAM Address Width: word address excludes byte lane bit
  )
  I_even_syncram_dp
  (
    .CLK_I    (mem_clk),

    .A_WE_I   (even_ram_we),
    .A_ADR_I  (dmem_even_turbo9_adr[TURBO9_SOC_RAM_ADDR_WIDTH-1:1]),
    .A_DAT_I  (dmem_even_turbo9_wr_dat),
    .A_DAT_O  (dmem_even_ram_rd_dat),

    .B_ADR_I  (pmem_even_turbo9_adr[TURBO9_SOC_RAM_ADDR_WIDTH-1:1]),
    .B_DAT_O  (pmem_even_ram_rd_dat)
  );

  // ROM (port A: data bus, port B: program bus)
  syncrom_dp
  #(
    .ROM_BYTE_WIDTH (1),
    .ROM_ADDR_WIDTH (WORD_ROM_ADDR_WIDTH),    // ROM Address Width: word address excludes byte lane bit
    .ROM_INIT_FILE  ("turbo9_boot_even.hex")  // ROM Init File: Turbo9 Bootloader, even bytes
  )
  I_even_syncrom_dp
  (
    .CLK_I    (mem_clk),

    .A_ADR_I  (dmem_even_turbo9_adr[TURBO9_SOC_ROM_ADDR_WIDTH-1:1]),
    .A_DAT_O  (dmem_even_rom_rd_dat),

    .B_ADR_I  (pmem_even_turbo9_adr[TURBO9_SOC_ROM_ADDR_WIDTH-1:1]),
    .B_DAT_O  (pmem_even_rom_rd_dat)
  );


  ////////////////////////////////////////////////////////////// Odd Byte Lane
  //
  // RAM (port A: data bus, port B: program bus)
  syncram_dp
  #(
    .RAM_BYTE_WIDTH (1),
    .RAM_ADDR_WIDTH (WORD_RAM_ADDR_WIDTH)    // RAM Address Width: word address excludes byte lane bit
  )
  I_odd_syncram_dp
  (
    .CLK_I    (mem_clk),

    .A_WE_I   (odd_ram_we),
    .A_ADR_I  (dmem_odd_turbo9_adr[TURBO9_SOC_RAM_ADDR_WIDTH-1:1]),
    .A_DAT_I  (dmem_odd_turbo9_wr_dat),
    .A_DAT_O  (dmem_odd_ram_rd_dat),

    .B_ADR_I  (pmem_odd_turbo9_adr[TURBO9_SOC_RAM_ADDR_WIDTH-1:1]),
    .B_DAT_O  (pmem_odd_ram_rd_dat)
  );

  // ROM (port A: data bus, port B: program bus)
  syncrom_dp
  #(
    .ROM_BYTE_WIDTH (1),
    .ROM_ADDR_WIDTH (WORD_ROM_ADDR_WIDTH),    // ROM Address Width: word address excludes byte lane bit
    .ROM_INIT_FILE  ("turbo9_boot_odd.hex")   // ROM Init File: Turbo9 Bootloader, odd bytes
  )
  I_odd_syncrom_dp
  (
    .CLK_I    (mem_clk),

    .A_ADR_I  (dmem_odd_turbo9_adr[TURBO9_SOC_ROM_ADDR_WIDTH-1:1]),
    .A_DAT_O  (dmem_odd_rom_rd_dat),

    .B_ADR_I  (pmem_odd_turbo9_adr[TURBO9_SOC_ROM_ADDR_WIDTH-1:1]),
    .B_DAT_O  (pmem_odd_rom_rd_dat)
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
      soc_cfg_rom_en_reg <= dmem_even_turbo9_wr_dat[0];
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
    .CLK_I      (CLK_I                  ),
    .RST_I      (SOFT_RST_I             ),
    .WE_I       (gpo_port_0_wr_en       ),
    .DAT_I      (dmem_odd_turbo9_wr_dat ),
    .DAT_O      (gpo_port_0_rd_dat      ),
    .GPO_PORT_O (GPO_PORT_0_O           )
  );

  gpo_port I_gpo_port_1
  (
    .CLK_I      (CLK_I                  ),
    .RST_I      (SOFT_RST_I             ),
    .WE_I       (gpo_port_1_wr_en       ),
    .DAT_I      (dmem_even_turbo9_wr_dat),
    .DAT_O      (gpo_port_1_rd_dat      ),
    .GPO_PORT_O (GPO_PORT_1_O           )
  );

  gpo_port I_gpo_port_2
  (
    .CLK_I      (CLK_I                  ),
    .RST_I      (SOFT_RST_I             ),
    .WE_I       (gpo_port_2_wr_en       ),
    .DAT_I      (dmem_odd_turbo9_wr_dat ),
    .DAT_O      (gpo_port_2_rd_dat      ),
    .GPO_PORT_O (GPO_PORT_2_O           )
  );

  gpo_port I_gpo_port_3
  (
    .CLK_I      (CLK_I                  ),
    .RST_I      (SOFT_RST_I             ),
    .WE_I       (gpo_port_3_wr_en       ),
    .DAT_I      (dmem_even_turbo9_wr_dat),
    .DAT_O      (gpo_port_3_rd_dat      ),
    .GPO_PORT_O (GPO_PORT_3_O           )
  );

  gpo_port I_gpo_port_4
  (
    .CLK_I      (CLK_I                  ),
    .RST_I      (SOFT_RST_I             ),
    .WE_I       (gpo_port_4_wr_en       ),
    .DAT_I      (dmem_odd_turbo9_wr_dat ),
    .DAT_O      (gpo_port_4_rd_dat      ),
    .GPO_PORT_O (GPO_PORT_4_O           )
  );

  gpo_port I_gpo_port_5
  (
    .CLK_I      (CLK_I                  ),
    .RST_I      (SOFT_RST_I             ),
    .WE_I       (gpo_port_5_wr_en       ),
    .DAT_I      (dmem_even_turbo9_wr_dat),
    .DAT_O      (gpo_port_5_rd_dat      ),
    .GPO_PORT_O (GPO_PORT_5_O           )
  );


  // UART
  t6551 I_t6551
  (
    // Inputs: Clock & Reset
    .RST_I            (SOFT_RST_I         ),
    .CLK_I            (CLK_I              ),

    // Inputs
    .TX_DATA_I        (dmem_even_turbo9_wr_dat ),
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
    .RST_I        (SOFT_RST_I             ),
    .CLK_I        (CLK_I                  ),

    // Inputs
    .DATA_I       (dmem_even_turbo9_wr_dat),
    .CTRL_WR_EN_I (rti_cnt_ctrl_wr_en     ),
    .CNT_RD_MSB_I (rti_cnt_rd_msb         ),

    // Outputs
    .CTRL_DATA_O  (rti_cnt_ctrl_dat       ),
    .CNT_DATA_O   (rti_cnt_rd_dat         ),
    .IRQ_O        (rti_cnt_irq            )
  );


  // Read Data Mux & Enables (Data Bus, Even Bytes)
  always @* begin
    // Defaults
    dmem_even_turbo9_rd_dat = 8'h00;
    acia_data_rd_en         = 1'b0;
    rti_cnt_rd_msb          = 1'b0;
    //
    case (dmem_even_turbo9_adr_reg[15:8])
      //
      8'hFF: begin
        case (dmem_even_turbo9_adr_reg[7:0])
          /////////// FFFF - FF20 : ROM / RAM
          default: dmem_even_turbo9_rd_dat = dmem_even_mem_rd_dat;
          /////////// FF1F - FF00 : I/O Space
          8'h1E:   dmem_even_turbo9_rd_dat = gpi_port_1_rd_dat;
          8'h1C:   dmem_even_turbo9_rd_dat = gpi_port_3_rd_dat;
          8'h1A:   dmem_even_turbo9_rd_dat = gpi_port_5_rd_dat;
          8'h18:   dmem_even_turbo9_rd_dat = 8'h00; // Reserved
          8'h16:   dmem_even_turbo9_rd_dat = gpo_port_1_rd_dat;
          8'h14:   dmem_even_turbo9_rd_dat = gpo_port_3_rd_dat;
          8'h12:   dmem_even_turbo9_rd_dat = gpo_port_5_rd_dat;
          8'h10,
          8'h0E,
          8'h0C:   dmem_even_turbo9_rd_dat = 8'h00; // Reserved
          8'h0A: begin
            dmem_even_turbo9_rd_dat = acia_data_rd_dat;
            acia_data_rd_en         = dmem_even_turbo9_re_en_reg;
          end
          8'h08:   dmem_even_turbo9_rd_dat = 8'h00; // Reserved
          8'h06:   dmem_even_turbo9_rd_dat = rti_cnt_ctrl_dat;
          8'h04:   dmem_even_turbo9_rd_dat = rti_cnt_rd_dat[15: 8];
          8'h02: begin
            dmem_even_turbo9_rd_dat = rti_cnt_rd_dat[31:24];
            rti_cnt_rd_msb          = dmem_even_turbo9_re_en_reg;
          end
          8'h00:   dmem_even_turbo9_rd_dat = soc_cfg_rd_dat;
        endcase
      end
      //
      8'hFE,
      8'hFD,
      8'hFC: begin
        /////////// FEFF - FC00 : ROM / RAM
        dmem_even_turbo9_rd_dat = dmem_even_mem_rd_dat;
      end
      //
      default: begin
        /////////// FBFF - 0000 : RAM
        dmem_even_turbo9_rd_dat = dmem_even_ram_rd_dat;
      end
      //
    endcase
  end

  // Read Data Mux (Data Bus, Odd Bytes)
  always @* begin
    // Defaults
    dmem_odd_turbo9_rd_dat = 8'h00;
    //
    case (dmem_odd_turbo9_adr_reg[15:8])
      //
      8'hFF: begin
        case (dmem_odd_turbo9_adr_reg[7:0])
          /////////// FFFF - FF20 : ROM / RAM
          default: dmem_odd_turbo9_rd_dat = dmem_odd_mem_rd_dat;
          /////////// FF1F - FF00 : I/O Space
          8'h1F:   dmem_odd_turbo9_rd_dat = gpi_port_0_rd_dat;
          8'h1D:   dmem_odd_turbo9_rd_dat = gpi_port_2_rd_dat;
          8'h1B:   dmem_odd_turbo9_rd_dat = gpi_port_4_rd_dat;
          8'h19:   dmem_odd_turbo9_rd_dat = 8'h00; // Reserved
          8'h17:   dmem_odd_turbo9_rd_dat = gpo_port_0_rd_dat;
          8'h15:   dmem_odd_turbo9_rd_dat = gpo_port_2_rd_dat;
          8'h13:   dmem_odd_turbo9_rd_dat = gpo_port_4_rd_dat;
          8'h11,
          8'h0F,
          8'h0D:   dmem_odd_turbo9_rd_dat = 8'h00; // Reserved
          8'h0B:   dmem_odd_turbo9_rd_dat = acia_status_rd_dat;
          8'h09,
          8'h07:   dmem_odd_turbo9_rd_dat = 8'h00; // Reserved
          8'h05:   dmem_odd_turbo9_rd_dat = rti_cnt_rd_dat[ 7: 0];
          8'h03:   dmem_odd_turbo9_rd_dat = rti_cnt_rd_dat[23:16];
          8'h01:   dmem_odd_turbo9_rd_dat = 8'h00; // Reserved
        endcase
      end
      //
      8'hFE,
      8'hFD,
      8'hFC: begin
        /////////// FEFF - FC00 : ROM / RAM
        dmem_odd_turbo9_rd_dat = dmem_odd_mem_rd_dat;
      end
      //
      default: begin
        /////////// FBFF - 0000 : RAM
        dmem_odd_turbo9_rd_dat = dmem_odd_ram_rd_dat;
      end
      //
    endcase
  end


  // Read Data Mux (Program Bus, Even Bytes): same ROM overlay window, no I/O
  always @* begin
    case (pmem_even_turbo9_adr_reg[15:8])
      //
      8'hFF,
      8'hFE,
      8'hFD,
      8'hFC: begin
        /////////// FFFF - FC00 : ROM / RAM
        pmem_even_turbo9_rd_dat = pmem_even_mem_rd_dat;
      end
      //
      default: begin
        /////////// FBFF - 0000 : RAM
        pmem_even_turbo9_rd_dat = pmem_even_ram_rd_dat;
      end
      //
    endcase
  end

  // Read Data Mux (Program Bus, Odd Bytes): same ROM overlay window, no I/O
  always @* begin
    case (pmem_odd_turbo9_adr_reg[15:8])
      //
      8'hFF,
      8'hFE,
      8'hFD,
      8'hFC: begin
        /////////// FFFF - FC00 : ROM / RAM
        pmem_odd_turbo9_rd_dat = pmem_odd_mem_rd_dat;
      end
      //
      default: begin
        /////////// FBFF - 0000 : RAM
        pmem_odd_turbo9_rd_dat = pmem_odd_ram_rd_dat;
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
