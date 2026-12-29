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
// Description: Turbo9 microsequencer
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

module turbo9_microsequencer
(
  // Inputs: Clock & Reset
  input          RST_I,
  input          CLK_I,
  // Inputs         
  input          STALL_MICROCYCLE_I,
  input          CONDITION_I,
  input    [1:0] MICRO_SEQ_OP_I,
  input    [7:0] MICRO_SEQ_BRANCH_ADDR_I,
  input    [7:0] JUMP_TABLE_A_I,
  input    [7:0] JUMP_TABLE_B_I,
  // Outputs
  output         MICROCYCLE_START_O,
  output   [7:0] MICROCODE_ADR_O,
  output         JTA_MICRO_OP_O
);


/////////////////////////////////////////////////////////////////////////////
//                             INTERNAL SIGNALS
/////////////////////////////////////////////////////////////////////////////

reg    [7:0] micro_pc_reg;
reg    [7:0] micro_pc_nxt;
wire   [7:0] micro_pc_inc;
localparam   micro_pc_rst = 8'h00;

reg          microcycle_start_reg;
localparam   microcycle_start_rst = 1'b1;

// Note this encoding is critical.
// partially decoded for speed
localparam  OP_JUMP                 = 2'b00;
localparam  OP_JUMP_TABLE_B         = 2'b01;
localparam  OP_JUMP_TABLE_A_NEXT_PC = 2'b10;

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                            NEXT STATE LOGIC
/////////////////////////////////////////////////////////////////////////////

assign micro_pc_inc = micro_pc_reg + 8'h01;

always @* begin
  
  // Default State
  micro_pc_nxt = micro_pc_rst;

  // Next State Logic
  // JTA ignores CONDITION_I. JUMP and JUMP_TABLE_B take it, FALSE = continue.
  if      (MICRO_SEQ_OP_I[1]) micro_pc_nxt = JUMP_TABLE_A_I;          // INFO: Partial decode OP_JUMP_TABLE_A_NEXT_PC
  else if (CONDITION_I)       micro_pc_nxt = MICRO_SEQ_OP_I[0] ? JUMP_TABLE_B_I            // INFO: Partial decode OP_JUMP_TABLE_B
                                                               : MICRO_SEQ_BRANCH_ADDR_I;  // OP_JUMP
  else                        micro_pc_nxt = micro_pc_inc;

end
/////////////////////////////////////////////////////////////////////////////



/////////////////////////////////////////////////////////////////////////////
//                                REGISTERS
/////////////////////////////////////////////////////////////////////////////
`ifdef TURBO9_RTL_SYNC_RESET
always @(posedge CLK_I) begin
`else
always @(posedge CLK_I, posedge RST_I) begin
`endif
  if (RST_I) begin

`ifdef TURBO9_RTL_MIN_RESET 
    micro_pc_reg         <= micro_pc_rst;          // INFO: RESET_YES
    microcycle_start_reg <= microcycle_start_rst;  // INFO: RESET_YES
`else
    micro_pc_reg         <= micro_pc_rst;
    microcycle_start_reg <= microcycle_start_rst;
`endif
  end else begin

    if (~STALL_MICROCYCLE_I) begin
      micro_pc_reg  <= micro_pc_nxt;
      microcycle_start_reg <= 1'b1;
    end else begin
      microcycle_start_reg <= 1'b0;
    end
  end
end
/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                             ASSIGN OUTPUTS
/////////////////////////////////////////////////////////////////////////////

assign JTA_MICRO_OP_O     = MICRO_SEQ_OP_I[1]; // INFO: Partial decode OP_JUMP_TABLE_A_NEXT_PC
assign MICROCYCLE_START_O = microcycle_start_reg;
assign MICROCODE_ADR_O    = STALL_MICROCYCLE_I ? micro_pc_reg : micro_pc_nxt;

/////////////////////////////////////////////////////////////////////////////

endmodule

