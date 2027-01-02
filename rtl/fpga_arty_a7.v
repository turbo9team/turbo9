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
// Description: FPGA top level for the Digilent Arty A7-35 and A7-100.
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

module fpga_arty_a7
(
  // Inputs: Clock & Reset
  input        CLK100MHZ,
  input        ck_rst,       // active low

  // Inputs
  input  [3:0] sw,           // active high
  input  [3:0] btn,          // active high
  input        uart_txd_in,

  // Outputs
  output       uart_rxd_out,
  output [3:0] led,
  output       led0_b,
  output       led0_g,
  output       led0_r,
  output       led1_b,
  output       led1_g,
  output       led1_r,
  output       led2_b,
  output       led2_g,
  output       led2_r,
  output       led3_b,
  output       led3_g,
  output       led3_r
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
assign gpi_port_2 = {4'h0, 1'b0, btn[2:0]}; // btn[3] is the soft reset
assign gpi_port_3 = 8'hA7;                  // Board ID
assign gpi_port_4 = {4'h0, sw[3:0]};
assign gpi_port_5 = 8'h00;

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                                   LOGIC
/////////////////////////////////////////////////////////////////////////////

fpga_top I_fpga_top
(
  // Inputs: Clock & Reset
  .CLK100MHZ    (CLK100MHZ   ),
  .HARD_RST_I   (~ck_rst     ),
  .SOFT_RST_I   (btn[3]      ),

  // Inputs
  .RXD_PIN_I    (uart_txd_in ),
  .GPI_PORT_0_I (gpi_port_0  ),
  .GPI_PORT_1_I (gpi_port_1  ),
  .GPI_PORT_2_I (gpi_port_2  ),
  .GPI_PORT_3_I (gpi_port_3  ),
  .GPI_PORT_4_I (gpi_port_4  ),
  .GPI_PORT_5_I (gpi_port_5  ),

  // Outputs: Clock & Reset for the board logic
  .CLK_O        (soc_clk     ),
  .RST_O        (soc_rst     ),

  // Outputs
  .TXD_PIN_O    (uart_rxd_out),
  .GPO_PORT_0_O (gpo_port_0  ),
  .GPO_PORT_1_O (gpo_port_1  ),
  .GPO_PORT_2_O (gpo_port_2  ),
  .GPO_PORT_3_O (gpo_port_3  ),
  .GPO_PORT_4_O (gpo_port_4  ),
  .GPO_PORT_5_O (gpo_port_5  )
);

// GPO ports 0 to 3 are the 7-segment digits on the Basys 3, unused here
fpga_leds I_fpga_leds
(
  // Inputs: Clock & Reset
  .CLK_I    (soc_clk        ),
  .RST_I    (soc_rst        ),

  // Inputs
  .LED_I    (gpo_port_4[7:4]),
  .LED_R_I  (gpo_port_5[7:4]),
  .LED_G_I  (gpo_port_4[3:0]),
  .LED_B_I  (gpo_port_5[3:0]),

  // Outputs
  .LED_O    (led            ),
  .LED0_B_O (led0_b         ),
  .LED0_G_O (led0_g         ),
  .LED0_R_O (led0_r         ),
  .LED1_B_O (led1_b         ),
  .LED1_G_O (led1_g         ),
  .LED1_R_O (led1_r         ),
  .LED2_B_O (led2_b         ),
  .LED2_G_O (led2_g         ),
  .LED2_R_O (led2_r         ),
  .LED3_B_O (led3_b         ),
  .LED3_G_O (led3_g         ),
  .LED3_R_O (led3_r         )
);

/////////////////////////////////////////////////////////////////////////////

endmodule
