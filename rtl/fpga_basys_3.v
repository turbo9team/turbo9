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
// Copyright (c) 2020-2027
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
// Description: FPGA top level for the Digilent Basys 3.
// Maps the board pins to the shared core.
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 01.01.2027 - Kevin Phillipson
//   File created
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                                  MODULE
/////////////////////////////////////////////////////////////////////////////
`include "turbo9_rtl_config.vh"

module fpga_basys_3
(
  // Inputs: Clock & Reset
  input         clk,     // 100 MHz
  input         btnU,    // hard reset, active high
  input         btnD,    // soft reset, active high

  // Inputs
  input         btnL,    // active high
  input         btnC,    // active high
  input         btnR,    // active high
  input  [15:0] sw,      // active high
  input         RsRx,

  // Outputs
  output        RsTx,
  output [15:0] led,
  output  [6:0] seg,     // active low, {g, f, e, d, c, b, a}
  output        seg_dp,  // active low
  output  [3:0] seg_an   // active low
);

/////////////////////////////////////////////////////////////////////////////

/////////////////////////////////////////////////////////////////////////////
//                             INTERNAL SIGNALS
/////////////////////////////////////////////////////////////////////////////

wire        soc_clk;
wire        soc_rst;

wire  [7:0] gpi_port_0;
wire  [7:0] gpi_port_1;
wire  [7:0] gpi_port_2;
wire  [7:0] gpi_port_3;
wire  [7:0] gpi_port_4;
wire  [7:0] gpi_port_5;

wire  [7:0] gpo_port_0;
wire  [7:0] gpo_port_1;
wire  [7:0] gpo_port_2;
wire  [7:0] gpo_port_3;
wire  [7:0] gpo_port_4;
wire  [7:0] gpo_port_5;

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                               GPI PORT MAP
/////////////////////////////////////////////////////////////////////////////

assign gpi_port_0 = 8'h00;
assign gpi_port_1 = 8'h00;
assign gpi_port_2 = {4'h0, 1'b0, btnL, btnC, btnR};
assign gpi_port_3 = 8'hB3;                  // Board ID
assign gpi_port_4 = sw[7:0];
assign gpi_port_5 = sw[15:8];

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                                   LOGIC
/////////////////////////////////////////////////////////////////////////////

fpga_top I_fpga_top
(
  // Inputs: Clock & Reset
  .CLK100MHZ    (clk       ),
  .HARD_RST_I   (btnU      ),
  .SOFT_RST_I   (btnD      ),

  // Inputs
  .RXD_PIN_I    (RsRx      ),
  .GPI_PORT_0_I (gpi_port_0),
  .GPI_PORT_1_I (gpi_port_1),
  .GPI_PORT_2_I (gpi_port_2),
  .GPI_PORT_3_I (gpi_port_3),
  .GPI_PORT_4_I (gpi_port_4),
  .GPI_PORT_5_I (gpi_port_5),

  // Outputs: Clock & Reset for the board logic
  .CLK_O        (soc_clk   ),
  .RST_O        (soc_rst   ),

  // Outputs
  .TXD_PIN_O    (RsTx      ),
  .GPO_PORT_0_O (gpo_port_0),
  .GPO_PORT_1_O (gpo_port_1),
  .GPO_PORT_2_O (gpo_port_2),
  .GPO_PORT_3_O (gpo_port_3),
  .GPO_PORT_4_O (gpo_port_4),
  .GPO_PORT_5_O (gpo_port_5)
);

seg7_scan I_seg7_scan
(
  // Inputs: Clock & Reset
  .CLK_I      (soc_clk      ),
  .RST_I      (soc_rst      ),

  // Inputs
  .SEG_0_I    (gpo_port_0   ),
  .SEG_1_I    (gpo_port_1   ),
  .SEG_2_I    (gpo_port_2   ),
  .SEG_3_I    (gpo_port_3   ),

  // Outputs
  .SEG_N_O    ({seg_dp, seg}),
  .SEG_AN_N_O (seg_an       )
);

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                              ASSIGN OUTPUTS
/////////////////////////////////////////////////////////////////////////////

assign led = {gpo_port_5, gpo_port_4};

/////////////////////////////////////////////////////////////////////////////

endmodule
