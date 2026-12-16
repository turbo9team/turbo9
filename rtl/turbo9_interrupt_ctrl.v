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
// Description: Interrupt control. Pending IRQ/FIRQ/NMI, NMI edge detect,
// priority, and the registered take/type decision used at the
// instruction boundary (JUMP_TABLE_A_NEXT_PC).
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 12.09.2026 - Kevin Phillipson
//   File created
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                                MODULE
/////////////////////////////////////////////////////////////////////////////

`include "turbo9_rtl_config.vh"

module turbo9_interrupt_ctrl
(
  // Inputs: Clock & Reset
  input         RST_I,
  input         CLK_I,
  input         STALL_MICROCYCLE_I,

  // Inputs: Interrupt pins (active high, synchronous to CLK_I)
  input         IRQ_I,
  input         FIRQ_I,
  input         NMI_I,

  // Inputs: CPU state
  input         CCR_I_NXT_I,        // next-state CC I bit (ccr.v)
  input         CCR_F_NXT_I,        // next-state CC F bit (ccr.v)
  input         NMI_MSK_NXT_I,      // next-state NMI mask (ccr.v)
  input         INTERRUPT_ACK_I,    // ACK from uRTL micro_op interrupt handler

  // Outputs
  output        INTERRUPT_REQ_O,    // REQ to decode stage
  output [15:0] INTERRUPT_VEC_O     // VEC to decode stage
);

/////////////////////////////////////////////////////////////////////////////
//                             INTERNAL SIGNALS
/////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////// Interrupt types
//
localparam  RST_VEC  = 16'hFFFE;
localparam  NMI_VEC  = 16'hFFFC;
localparam  SWI_VEC  = 16'hFFFA;
localparam  IRQ_VEC  = 16'hFFF8;
localparam  FIRQ_VEC = 16'hFFF6;
localparam  SWI2_VEC = 16'hFFF4;
localparam  SWI3_VEC = 16'hFFF2;

//////////////////////////////////////// Decision
//

wire        nmi_ack;
reg         nmi_dly_reg;
wire        nmi_posedge;

wire        nmi_req_nxt;
reg         nmi_req_reg;

wire        firq_req;
wire        irq_req;

wire        interrupt_req_nxt;
reg         interrupt_req_reg;

wire  [2:0] interrupt_vec_nxt;
reg   [2:0] interrupt_vec_reg;
//
////////////////////////////////////////

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                                   LOGIC
/////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////// NMI edge + pending
//
// Edges before arming are dropped, not held (6809 reset behavior). A new
// edge in the same cycle the old NMI is taken stays pending.
//

assign nmi_posedge = ~nmi_dly_reg & NMI_I;

assign nmi_ack = INTERRUPT_ACK_I & ~STALL_MICROCYCLE_I &  /// TODO: lets discuss the STALL_MICROCYCLE implications
                   (interrupt_vec_reg == NMI_VEC[3:1]);   /// TODO: Why check the vec?

assign nmi_req_nxt = (nmi_posedge & ~NMI_MSK_NXT_I) | (nmi_req_reg & ~nmi_ack);



//////////////////////////////////////// Priority: NMI > FIRQ > IRQ
//
// Masks use next-state CC so interrupt_req_reg is exact for the CC the boundary
// word sees. Relies on no microcode word writing CC in the same word as
// JUMP_TABLE_A_NEXT_PC (ANDCC/ORCC exit via GO_NEW_PC).
assign firq_req = FIRQ_I & ~CCR_F_NXT_I;
assign irq_req  = IRQ_I  & ~CCR_I_NXT_I;

assign interrupt_req_nxt = nmi_req_nxt | firq_req | irq_req;

assign interrupt_vec_nxt = (nmi_req_nxt) ?  NMI_VEC[3:1] :
                           (firq_req)    ? FIRQ_VEC[3:1] :
                                            IRQ_VEC[3:1] ; // irq_req

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                                REGISTERS
/////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////// NMI (runs through stalls)
//
`ifdef TURBO9_RTL_SYNC_RESET
always @(posedge CLK_I) begin
`else
always @(posedge CLK_I, posedge RST_I) begin
`endif
  if (RST_I) begin
    nmi_dly_reg <= 1'b0;
    nmi_req_reg <= 1'b0;
  end else begin
    nmi_dly_reg  <= NMI_I;
    nmi_req_reg  <= nmi_req_nxt;
  end
end
//
////////////////////////////////////////

//////////////////////////////////////// Decision (holds on stall)
//
// Held like the uop pipeline regs so the micro PC mux and the
// NEXT_INSTR_REQ gate see the same value across the ACK.
`ifdef TURBO9_RTL_SYNC_RESET
always @(posedge CLK_I) begin
`else
always @(posedge CLK_I, posedge RST_I) begin
`endif
  if (RST_I) begin
    //
    interrupt_req_reg  <= 1'b1;          // INFO: RESET_YES
    interrupt_vec_reg  <= RST_VEC[3:1];  // INFO: RESET_YES
    //
  end else begin
    if (~STALL_MICROCYCLE_I) begin   // TODO: why include STALL_MICROCYCLE_I
      interrupt_req_reg  <= interrupt_req_nxt;
      interrupt_vec_reg  <= interrupt_vec_nxt;
    end
  end
end
//
////////////////////////////////////////

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                             ASSIGN OUTPUTS
/////////////////////////////////////////////////////////////////////////////

assign INTERRUPT_REQ_O = interrupt_req_reg;
assign INTERRUPT_VEC_O = {12'hFFF, interrupt_vec_reg, 1'b0};

/////////////////////////////////////////////////////////////////////////////

endmodule
