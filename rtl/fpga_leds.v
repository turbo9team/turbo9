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
// Description: Arty A7 LED interface with PWM dimming
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 07.14.2023 - Kevin Phillipson
//   File header added
// 01.01.2027 - Kevin Phillipson
//   Drive all three colors of the RGB LEDs
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                                MODULE
/////////////////////////////////////////////////////////////////////////////
`include "turbo9_rtl_config.vh"

module fpga_leds
(
  // Inputs: Clock & Reset
  input CLK_I,
  input RST_I,

  // Inputs
  input  [3:0] LED_I,
  input  [3:0] LED_R_I,
  input  [3:0] LED_G_I,
  input  [3:0] LED_B_I,

  // Outputs
  output [3:0] LED_O,
  output       LED0_B_O,
  output       LED0_G_O,
  output       LED0_R_O,
  output       LED1_B_O,
  output       LED1_G_O,
  output       LED1_R_O,
  output       LED2_B_O,
  output       LED2_G_O,
  output       LED2_R_O,
  output       LED3_B_O,
  output       LED3_G_O,
  output       LED3_R_O

);

/////////////////////////////////////////////////////////////////////////////



/////////////////////////////////////////////////////////////////////////////
//                             INTERNAL SIGNALS
/////////////////////////////////////////////////////////////////////////////

reg  [19:0] cnt_reg;

wire        led_on = (cnt_reg[19]    == 1'd0); // plain LEDs: 1/2 brightness
wire        rgb_on = (cnt_reg[19:12] == 8'd0); // RGB LEDs: 1/256, they are far brighter

reg   [3:0] led_reg;
reg   [3:0] led_r_reg;
reg   [3:0] led_g_reg;
reg   [3:0] led_b_reg;

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                                LOGIC
/////////////////////////////////////////////////////////////////////////////

`ifdef TURBO9_RTL_SYNC_RESET
always @(posedge CLK_I) begin
`else
always @(posedge CLK_I, posedge RST_I) begin
`endif
  if (RST_I) begin
    cnt_reg   <= 20'd0;
    led_reg   <= 4'd0;
    led_r_reg <= 4'd0;
    led_g_reg <= 4'd0;
    led_b_reg <= 4'd0;
  end else begin
    cnt_reg   <= cnt_reg + 20'd1;
    led_reg   <= LED_I   & {4{led_on}};
    led_r_reg <= LED_R_I & {4{rgb_on}};
    led_g_reg <= LED_G_I & {4{rgb_on}};
    led_b_reg <= LED_B_I & {4{rgb_on}};
  end
end

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                             ASSIGN OUTPUTS
/////////////////////////////////////////////////////////////////////////////

assign LED_O = led_reg;

assign LED0_R_O = led_r_reg[0];
assign LED1_R_O = led_r_reg[1];
assign LED2_R_O = led_r_reg[2];
assign LED3_R_O = led_r_reg[3];

assign LED0_G_O = led_g_reg[0];
assign LED1_G_O = led_g_reg[1];
assign LED2_G_O = led_g_reg[2];
assign LED3_G_O = led_g_reg[3];

assign LED0_B_O = led_b_reg[0];
assign LED1_B_O = led_b_reg[1];
assign LED2_B_O = led_b_reg[2];
assign LED3_B_O = led_b_reg[3];

/////////////////////////////////////////////////////////////////////////////

endmodule

