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
// Copyright (c) 2020-2026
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
// Description: 32-bit clock counter with a real time interrupt (RTI).
// The RTI ticks on the falling edge of a counter bit picked by RTIR, and
// a read of the counter MSB latches the low 24 bits for a clean read.
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 12.31.2026 - Kevin Phillipson
//   File created from clk_counter.v
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                                MODULE
/////////////////////////////////////////////////////////////////////////////
`include "turbo9_rtl_config.vh"

module rti_counter
(
  // Inputs: Clock & Reset
  input          RST_I,
  input          CLK_I,

  // Inputs
  input  [ 7:0]  DATA_I,
  input          CTRL_WR_EN_I,  // CPU write to CTRL
  input          CNT_RD_MSB_I,  // CPU read of CNT[31:24], latches CNT[23:0]

  // Outputs
  output [ 7:0]  CTRL_DATA_O,
  output [31:0]  CNT_DATA_O,
  output         IRQ_O
);

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                             INTERNAL SIGNALS
/////////////////////////////////////////////////////////////////////////////

// CTRL Register
//  | 7     | 6     | 5     | 4     | 3    | 2    | 1    | 0    |
//  | RTIR3 | RTIR2 | RTIR1 | RTIR0 | RTIF | RTIE | CNTC | CNTE |
localparam  CTRL_RTIR_MSB = 7;
localparam  CTRL_RTIR_LSB = 4;
localparam  CTRL_RTIF     = 3;
localparam  CTRL_RTIE     = 2;
localparam  CTRL_CNTC     = 1;
localparam  CTRL_CNTE     = 0;

reg   [3:0]   rti_rate_reg;
localparam    rti_rate_rst = 4'd0;

reg           rti_flag_reg;
localparam    rti_flag_rst = 1'b0;

reg           rti_enable_reg;
localparam    rti_enable_rst = 1'b0;

reg           cnt_enable_reg;
localparam    cnt_enable_rst = 1'b0;

wire          cnt_clear     = CTRL_WR_EN_I & DATA_I[CTRL_CNTC];
wire          rti_flag_clr  = CTRL_WR_EN_I & DATA_I[CTRL_RTIF];

// Counter & Read Latch
reg   [31:0]  cnt_reg;
localparam    cnt_rst = 32'd0;

reg   [23:0]  cnt_latch_reg;
localparam    cnt_latch_rst = 24'd0;

// RTI
reg           rti_tap;
reg           rti_tap_reg;
localparam    rti_tap_rst = 1'b0;

wire          rti_tick = ~rti_tap & rti_tap_reg;

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                             CONTROL REGISTER
/////////////////////////////////////////////////////////////////////////////
`ifdef TURBO9_RTL_SYNC_RESET
always @(posedge CLK_I) begin
`else
always @(posedge CLK_I, posedge RST_I) begin
`endif
  if (RST_I) begin
    rti_rate_reg   <= rti_rate_rst;   // INFO: RESET_YES CTRL reads back known
    rti_flag_reg   <= rti_flag_rst;   // INFO: RESET_YES drives IRQ_O
    rti_enable_reg <= rti_enable_rst; // INFO: RESET_YES drives IRQ_O
    cnt_enable_reg <= cnt_enable_rst; // INFO: RESET_YES counter paused until software runs it
  end else begin
    //
    if (CTRL_WR_EN_I) begin
      rti_rate_reg   <= DATA_I[CTRL_RTIR_MSB:CTRL_RTIR_LSB];
      rti_enable_reg <= DATA_I[CTRL_RTIE];
      cnt_enable_reg <= DATA_I[CTRL_CNTE];
    end
    //
    // Write 1 to clear. A tick in the same clock wins, so no tick is lost.
    if (rti_tick) begin
      rti_flag_reg   <= 1'b1;
    end else if (rti_flag_clr) begin
      rti_flag_reg   <= 1'b0;
    end
    //
  end
end
//
/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                               CLOCK COUNTER
/////////////////////////////////////////////////////////////////////////////
`ifdef TURBO9_RTL_SYNC_RESET
always @(posedge CLK_I) begin
`else
always @(posedge CLK_I, posedge RST_I) begin
`endif
  if (RST_I) begin
    cnt_reg <= cnt_rst; // INFO: RESET_YES a counter never flushes an unknown start
  end else begin
    if (cnt_clear) begin
      cnt_reg <= cnt_rst;
    end else if (cnt_enable_reg) begin
      cnt_reg <= cnt_reg + 32'd1;
    end
  end
end
//
/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                                READ LATCH
/////////////////////////////////////////////////////////////////////////////
// A read of CNT[31:24] returns the live byte and latches CNT[23:0] in the
// same clock, so the rest of a big endian read (LDD / LDD) sees that value.
`ifdef TURBO9_RTL_SYNC_RESET
always @(posedge CLK_I) begin
`else
always @(posedge CLK_I, posedge RST_I) begin
`endif
  if (RST_I) begin
`ifdef TURBO9_RTL_MIN_RESET
    //cnt_latch_reg <= cnt_latch_rst; // INFO: RESET_NO loaded by the CNT[31:24] read before use
`else
    cnt_latch_reg   <= cnt_latch_rst; // INFO: RESET_YES CNT reads back known
`endif
  end else begin
    if (CNT_RD_MSB_I) begin
      cnt_latch_reg <= cnt_reg[23:0];
    end
  end
end
//
/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                              RTI TAP SELECT
/////////////////////////////////////////////////////////////////////////////
// Tap bit n-1 falls once every 2^n clocks. x4 / x2 / x4 steps put the fine
// steps over the usual tick range (2.6 ms - 335 ms at 50 MHz).
always @* begin
  case (rti_rate_reg)
    4'd15   : rti_tap = cnt_reg[31]; // 2^32
    4'd14   : rti_tap = cnt_reg[29]; // 2^30
    4'd13   : rti_tap = cnt_reg[27]; // 2^28
    4'd12   : rti_tap = cnt_reg[25]; // 2^26
    4'd11   : rti_tap = cnt_reg[23]; // 2^24
    4'd10   : rti_tap = cnt_reg[22]; // 2^23
    4'd9    : rti_tap = cnt_reg[21]; // 2^22
    4'd8    : rti_tap = cnt_reg[20]; // 2^21
    4'd7    : rti_tap = cnt_reg[19]; // 2^20
    4'd6    : rti_tap = cnt_reg[18]; // 2^19
    4'd5    : rti_tap = cnt_reg[17]; // 2^18
    4'd4    : rti_tap = cnt_reg[16]; // 2^17
    4'd3    : rti_tap = cnt_reg[14]; // 2^15
    4'd2    : rti_tap = cnt_reg[12]; // 2^13
    4'd1    : rti_tap = cnt_reg[10]; // 2^11
    default : rti_tap = cnt_reg[ 8]; // 2^9
  endcase
end
//
/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                              RTI EDGE DETECT
/////////////////////////////////////////////////////////////////////////////
// Falling edge, so ticks land on CNT = k * 2^n. CNTC clears the edge flop
// with the counter, or a tap falling from 1 on the clear would be a false
// tick. A rate change can still give one early tick.
`ifdef TURBO9_RTL_SYNC_RESET
always @(posedge CLK_I) begin
`else
always @(posedge CLK_I, posedge RST_I) begin
`endif
  if (RST_I) begin
    rti_tap_reg <= rti_tap_rst; // INFO: RESET_YES an unknown 1 would be a false falling edge
  end else begin
    if (cnt_clear) begin
      rti_tap_reg <= rti_tap_rst;
    end else begin
      rti_tap_reg <= rti_tap;
    end
  end
end
//
/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                             ASSIGN OUTPUTS
/////////////////////////////////////////////////////////////////////////////

// CNTC reads 0, so LDA CTRL / STA CTRL clears RTIF without clearing CNT
assign CTRL_DATA_O = {rti_rate_reg, rti_flag_reg, rti_enable_reg, 1'b0, cnt_enable_reg};

// CNT[23:16] is live when read in the same access as CNT[31:24] (16-bit bus)
assign CNT_DATA_O  = {cnt_reg[31:24],
                      (CNT_RD_MSB_I) ? cnt_reg[23:16] : cnt_latch_reg[23:16],
                      cnt_latch_reg[15:0]};

assign IRQ_O       = rti_flag_reg & rti_enable_reg;

/////////////////////////////////////////////////////////////////////////////

endmodule
