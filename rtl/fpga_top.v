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
// Description: FPGA core shared by every board. Holds the reset synchronizers,
// the clock divider and the SoC. The board files (fpga_arty_a7.v,
// fpga_basys_3.v) map it to pins.
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 07.14.2023 - Kevin Phillipson
//   File header added
// 12.06.2026 - Kevin Phillipson
//   Include turbo9_rtl_config.vh
// 12.07.2026 - Kevin Phillipson
//   SoC variant picked by TURBO9_FPGA_SOC_* (turbo9_rtl_config.vh)
// 01.01.2027 - Kevin Phillipson
//   Board pins moved to fpga_arty_a7.v and fpga_basys_3.v
//   Reset synchronizers power up in reset
//   Added TURBO9_FPGA_SOC_WB_PIPELINE_REG (turbo9_rtl_config.vh)
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                                MODULE
/////////////////////////////////////////////////////////////////////////////
`include "turbo9_rtl_config.vh"

module fpga_top
(
  // Inputs: Clock & Reset
  input        CLK100MHZ,
  input        HARD_RST_I,   // Active high, straight from the pin
  input        SOFT_RST_I,   // Active high, straight from the pin

  // Inputs
  input        RXD_PIN_I,
  input  [7:0] GPI_PORT_0_I,
  input  [7:0] GPI_PORT_1_I,
  input  [7:0] GPI_PORT_2_I,
  input  [7:0] GPI_PORT_3_I,
  input  [7:0] GPI_PORT_4_I,
  input  [7:0] GPI_PORT_5_I,

  // Outputs: Clock & Reset for the board logic
  output       CLK_O,        // SoC clock, 50 MHz
  output       RST_O,        // Soft reset. Active high and synchronized to CLK_O

  // Outputs
  output       TXD_PIN_O,
  output [7:0] GPO_PORT_0_O,
  output [7:0] GPO_PORT_1_O,
  output [7:0] GPO_PORT_2_O,
  output [7:0] GPO_PORT_3_O,
  output [7:0] GPO_PORT_4_O,
  output [7:0] GPO_PORT_5_O
);

/////////////////////////////////////////////////////////////////////////////



/////////////////////////////////////////////////////////////////////////////
//                             INTERNAL SIGNALS
/////////////////////////////////////////////////////////////////////////////

`ifdef TURBO9_FPGA_SOC_WB_PIPELINE_REG
localparam  SOC_WB_PIPELINE_REG = 1;
`else
localparam  SOC_WB_PIPELINE_REG = 0;
`endif

// Initial values of 1 reset the SoC after configuration. yosys / nextpnr
// power up a flop without one as 0, and the SoC then hangs until a button reset.
reg         clk100_rst_meta = 1'b1;
reg         clk100_rst_sync = 1'b1;

wire        clk;

reg         hard_rst_meta = 1'b1;
reg         hard_rst_sync = 1'b1;

reg         soft_rst_meta = 1'b1;
reg         soft_rst_sync = 1'b1;

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                           CLOCK & RESET LOGIC
/////////////////////////////////////////////////////////////////////////////

//assign clk = CLK100MHZ;

// Reset synchronizers stay async-assert in both reset modes.

// Reset Synchro
always @(posedge CLK100MHZ, posedge HARD_RST_I) begin
  if (HARD_RST_I) begin
    clk100_rst_meta <= 1'b1;
    clk100_rst_sync <= 1'b1;
  end else begin
    clk100_rst_meta <= 1'b0;
    clk100_rst_sync <= clk100_rst_meta;
  end
end


clk_div I_clk_div
(
  // Inputs: Clock & Reset
  .CLK_I      (CLK100MHZ        ),
  .RST_I      (clk100_rst_sync  ),

  // Outputs
  .CLK_DIV2   (clk              )
);

// Hard Reset Synchro
always @(posedge clk, posedge clk100_rst_sync) begin
  if (clk100_rst_sync) begin
    hard_rst_meta <= 1'b1;
    hard_rst_sync <= 1'b1;
  end else begin
    hard_rst_meta <= 1'b0;
    hard_rst_sync <= hard_rst_meta;
  end
end

// Soft Reset Synchro
always @(posedge clk, posedge hard_rst_sync) begin
  if (hard_rst_sync) begin
    soft_rst_meta <= 1'b1;
    soft_rst_sync <= 1'b1;
  end else begin
    soft_rst_meta <= SOFT_RST_I; // Soft reset only works with clock on!
    soft_rst_sync <= soft_rst_meta;
  end
end

/////////////////////////////////////////////////////////////////////////////
//                                LOGIC
/////////////////////////////////////////////////////////////////////////////

// One instance name for every variant, so tb_fpga_top's paths never change.
`ifdef TURBO9_FPGA_SOC_TURBO9
soc_top
`elsif TURBO9_FPGA_SOC_TURBO9_R
soc_top_r
`elsif TURBO9_FPGA_SOC_TURBO9_GT
soc_top_gt
`elsif TURBO9_FPGA_SOC_TURBO9_GTS
soc_top_gts
`elsif TURBO9_FPGA_SOC_TURBO9_GTR
soc_top_gtr
`else // TURBO9_FPGA_SOC_TURBO9_S (default)
soc_top_s
`endif
#(
  .TURBO9_SOC_RAM_ADDR_WIDTH  (16                 ), // SoC RAM Address Width: 16=64KB
  .TURBO9_SOC_ROM_ADDR_WIDTH  ( 9                 ), // SoC ROM Address Width:  9=512B
  .TURBO9_SOC_WB_PIPELINE_REG (SOC_WB_PIPELINE_REG)  // SoC WB Pipeline Registers: True=1, False=0
)
I_soc_top
(
  // Inputs: Clock & Reset
  .HARD_RST_I   (hard_rst_sync), // Hard Reset. Active high and synchronized to CLK_I
  .SOFT_RST_I   (soft_rst_sync), // Soft Reset. Active high and synchronized to CLK_I
  .CLK_I        (clk          ), // Clock

  // Inputs
  .RXD_PIN_I    (RXD_PIN_I    ),
  .GPI_PORT_0_I (GPI_PORT_0_I ),
  .GPI_PORT_1_I (GPI_PORT_1_I ),
  .GPI_PORT_2_I (GPI_PORT_2_I ),
  .GPI_PORT_3_I (GPI_PORT_3_I ),
  .GPI_PORT_4_I (GPI_PORT_4_I ),
  .GPI_PORT_5_I (GPI_PORT_5_I ),

  // Outputs
  .TXD_PIN_O    (TXD_PIN_O    ),
  .GPO_PORT_0_O (GPO_PORT_0_O ),
  .GPO_PORT_1_O (GPO_PORT_1_O ),
  .GPO_PORT_2_O (GPO_PORT_2_O ),
  .GPO_PORT_3_O (GPO_PORT_3_O ),
  .GPO_PORT_4_O (GPO_PORT_4_O ),
  .GPO_PORT_5_O (GPO_PORT_5_O )
);

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                             ASSIGN OUTPUTS
/////////////////////////////////////////////////////////////////////////////

assign CLK_O = clk;
assign RST_O = soft_rst_sync;

/////////////////////////////////////////////////////////////////////////////

endmodule
