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
// Description: Scanner for a four digit 7-segment display with shared segments.
// Lights one digit at a time, fast enough to look steady.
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

module seg7_scan
(
  // Inputs: Clock & Reset
  input        CLK_I,
  input        RST_I,

  // Inputs: one port per digit, 1 = segment on, {dp, g, f, e, d, c, b, a}
  input  [7:0] SEG_0_I,    // right digit
  input  [7:0] SEG_1_I,
  input  [7:0] SEG_2_I,
  input  [7:0] SEG_3_I,    // left digit

  // Outputs: active low
  output [7:0] SEG_N_O,    // {dp, g, f, e, d, c, b, a}
  output [3:0] SEG_AN_N_O  // digit select
);

/////////////////////////////////////////////////////////////////////////////

/////////////////////////////////////////////////////////////////////////////
//                             INTERNAL SIGNALS
/////////////////////////////////////////////////////////////////////////////

// 2^16 clocks per digit: at 50 MHz the display refreshes at 190 Hz
reg  [17:0] cnt_reg;
localparam  cnt_rst = 18'd0;

wire  [1:0] digit = cnt_reg[17:16];

// All digits stay off for the first 20 us of a slot. The digit drivers turn
// off slowly, and the old digit would ghost the new segments.
wire        blank = (cnt_reg[15:10] == 6'd0);

reg   [7:0] seg;
reg   [7:0] seg_reg;
localparam  seg_rst = 8'h00;

reg   [3:0] seg_an;
reg   [3:0] seg_an_reg;
localparam  seg_an_rst = 4'h0;

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                                   LOGIC
/////////////////////////////////////////////////////////////////////////////

// Digit Mux
always @* begin
  case (digit)
    2'd3    : seg = SEG_3_I;
    2'd2    : seg = SEG_2_I;
    2'd1    : seg = SEG_1_I;
    default : seg = SEG_0_I;
  endcase
end

// Digit Select
always @* begin
  seg_an        = 4'h0;
  seg_an[digit] = ~blank;
end

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                                 REGISTERS
/////////////////////////////////////////////////////////////////////////////

`ifdef TURBO9_RTL_SYNC_RESET
always @(posedge CLK_I) begin
`else
always @(posedge CLK_I, posedge RST_I) begin
`endif
  if (RST_I) begin
    cnt_reg    <= cnt_rst;
    seg_reg    <= seg_rst;
    seg_an_reg <= seg_an_rst;
  end else begin
    cnt_reg    <= cnt_reg + 18'd1;
    seg_reg    <= seg;
    seg_an_reg <= seg_an;
  end
end

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                              ASSIGN OUTPUTS
/////////////////////////////////////////////////////////////////////////////

assign SEG_N_O    = ~seg_reg;
assign SEG_AN_N_O = ~seg_an_reg;

/////////////////////////////////////////////////////////////////////////////

endmodule
