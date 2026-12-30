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
  input         CCR_I_NXT_I,              // next-state CC I bit (ccr.v)
  input         CCR_F_NXT_I,              // next-state CC F bit (ccr.v)
  input         NMI_MSK_NXT_I,            // next-state NMI mask (ccr.v)
  input   [1:0] INSTR_INTERRUPT_FLAGS_I,  // flags from instr_pre_decode
  input  [15:0] INSTR_IDATA_I,            // IDATA from instr_pre_decode
  input   [3:0] INSTR_AR_SEL_I,           // AR from instr_pre_decode
  input   [3:0] INSTR_R1_SEL_I,           // R1 from instr_pre_decode
  input   [3:0] INSTR_R2_SEL_I,           // R2 from instr_pre_decode
  input         INSTR_INH_EN_I,           // INH_EN from instr_pre_decode
  input         INSTR_DIRECT_EN_I,        // DIRECT_EN from instr_pre_decode
  input   [7:0] INSTR_STK_POSTBYTE_I,     // stack postbyte from instr_pre_decode
  input   [7:0] INSTR_JUMP_TABLE_A_I,     // JTA from urtl decode
  input   [7:0] INSTR_JUMP_TABLE_B_I,     // JTB from urtl decode
  input         INTERRUPT_ACK_I,          // boundary taken by interrupt (dispatch)

  // Outputs
  output            INTERRUPT_REQ_O,          // REQ to microsequencer
  output            SYNC_OP_REQ_O,            // SYNC wake (any line) to ccr
  output reg [15:0] INTERRUPT_IDATA_O,        // IDATA to uop_data_reg
  output reg  [3:0] INTERRUPT_AR_SEL_O,       // AR to reg_addr_ctrl
  output reg  [3:0] INTERRUPT_R1_SEL_O,       // R1 to reg_addr_ctrl
  output      [3:0] INTERRUPT_R2_SEL_O,       // R2 to reg_addr_ctrl (not muxed)
  output reg        INTERRUPT_INH_EN_O,       // INH_EN to reg_addr_ctrl
  output reg        INTERRUPT_DIRECT_EN_O,    // DIRECT_EN to uop_direct_en_reg
  output reg  [7:0] INTERRUPT_STK_POSTBYTE_O, // stack postbyte to reg_addr_ctrl
  output reg  [7:0] INTERRUPT_JUMP_TABLE_A_O, // JTA to microsequencer
  output reg  [7:0] INTERRUPT_JUMP_TABLE_B_O, // JTB to uop_jump_table_b_reg
  output reg  [1:0] INTERRUPT_FLAGS_O         // flags to uop_interrupt_flags_reg
);

/////////////////////////////////////////////////////////////////////////////
//                             INTERNAL SIGNALS
/////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////// Interrupt types
//
localparam  NMI_VEC  = 16'hFFFC;
localparam  SWI_VEC  = 16'hFFFA;
localparam  IRQ_VEC  = 16'hFFF8;
localparam  FIRQ_VEC = 16'hFFF6;
localparam  SWI2_VEC = 16'hFFF4;
localparam  SWI3_VEC = 16'hFFF2;

//////////////////////////////////////// Microcode addresses (keep in sync with turbo9_urtl.asm)
//
localparam  INTERRUPT_ADDR        = 8'h00; // INTERRUPT label (ORG $00)
localparam  INTERRUPT_GO_VEC_ADDR = 8'h04; // INTERRUPT_GO_VEC label (keep in sync with turbo9_urtl.asm)

localparam  IF_11o1oooo = 2'h0;
localparam  IF_1oo1oooo = 2'h1;
localparam  IF_01o1oooo = 2'h2;
localparam  IF_1ooooooo = 2'h3;

localparam  NMI_TYPE   = IF_11o1oooo;
localparam  IRQ_TYPE   = IF_1oo1oooo;
localparam  FIRQ_TYPE  = IF_01o1oooo;
localparam  INSTR_TYPE = IF_1ooooooo; // SWI2/SWI3/CWAI/SYNC (SWI gets IF_11o1oooo from instr_pre_decode)

// Register Select Defines
localparam ZERO              = 4'b1111;
localparam IDATA             = 4'b1110;
localparam DMEM_RD           = 4'b1101;
localparam EA                = 4'b1100;
localparam DPR               = 4'b1011;
localparam CCR               = 4'b1010;
localparam B                 = 4'b1001;
localparam A                 = 4'b1000;
localparam SEXB              = 4'b0111;
//localparam                 = 4'b0110;
localparam PC                = 4'b0101;
localparam S                 = 4'b0100;
localparam U                 = 4'b0011;
localparam Y                 = 4'b0010;
localparam X                 = 4'b0001;
localparam D                 = 4'b0000;

wire        nmi_ack;
reg         nmi_dly_reg;
localparam  nmi_dly_rst = 1'b0;
wire        nmi_posedge;

wire        nmi_req_nxt;
reg         nmi_req_reg;
localparam  nmi_req_rst = 1'b0; // INFO: drop a latched edge (6809 "Clr NMI Logic")

wire        firq_req;
wire        irq_req;

wire        interrupt_req_nxt;
reg         interrupt_req_reg;
localparam  interrupt_req_rst = 1'b0;

wire        sync_op_req_nxt;
reg         sync_op_req_reg;
localparam  sync_op_req_rst = 1'b0;

wire  [1:0] interrupt_type_nxt;
reg   [1:0] interrupt_type_reg;
localparam  interrupt_type_rst = INSTR_TYPE; // INFO: no hardware request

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

assign nmi_ack = INTERRUPT_ACK_I & ~STALL_MICROCYCLE_I & (interrupt_type_reg == NMI_TYPE);

assign nmi_req_nxt = (nmi_posedge & ~NMI_MSK_NXT_I) | (nmi_req_reg & ~nmi_ack);



//////////////////////////////////////// Priority: NMI > FIRQ > IRQ
//
// Masks use next-state CC so interrupt_req_reg is exact for the CC the boundary
// word sees. Relies on no microcode word writing CC in the same word as
// JUMP_TABLE_A_NEXT_PC (ANDCC/ORCC exit via GO_NEW_PC).
assign firq_req = FIRQ_I & ~CCR_F_NXT_I;
assign irq_req  = IRQ_I  & ~CCR_I_NXT_I;

assign interrupt_req_nxt = nmi_req_nxt | firq_req | irq_req;

assign interrupt_type_nxt = (nmi_req_nxt) ? NMI_TYPE   :
                            (firq_req)    ? FIRQ_TYPE  :
                            (irq_req)     ? IRQ_TYPE   :
                                            INSTR_TYPE ;

//////////////////////////////////////// SYNC wake: any line, masks ignored
//
// NMI goes through nmi_req_nxt so an edge before arming can't wake SYNC.
// The JTA after the wake applies the masks (masked: next instruction).
assign sync_op_req_nxt = nmi_req_nxt | FIRQ_I | IRQ_I;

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
    //
`ifdef TURBO9_RTL_MIN_RESET
    // nmi_dly_reg <= nmi_dly_rst; // INFO: RESET_NO edge blocked by nmi_msk until S is written
    nmi_req_reg    <= nmi_req_rst; // INFO: RESET_YES drop a latched edge (it holds until taken)
`else
    nmi_dly_reg    <= nmi_dly_rst;
    nmi_req_reg    <= nmi_req_rst;
`endif
    //
  end else begin
    nmi_dly_reg  <= NMI_I;
    nmi_req_reg  <= nmi_req_nxt;
  end
end
//
////////////////////////////////////////

//////////////////////////////////////// Decision
//
`ifdef TURBO9_RTL_SYNC_RESET
always @(posedge CLK_I) begin
`else
always @(posedge CLK_I, posedge RST_I) begin
`endif
  if (RST_I) begin
    //
`ifdef TURBO9_RTL_MIN_RESET
    // interrupt_req_reg  <= interrupt_req_rst;  // INFO: RESET_NO recomputed every clock, read only on a JTA or wait word
    // interrupt_type_reg <= interrupt_type_rst; // INFO: RESET_NO recomputed every clock, read only on a JTA or wait word
    // sync_op_req_reg    <= sync_op_req_rst;    // INFO: RESET_NO recomputed every clock, read only by the SYNC wait word
`else
    interrupt_req_reg  <= interrupt_req_rst;
    interrupt_type_reg <= interrupt_type_rst;
    sync_op_req_reg    <= sync_op_req_rst;
`endif
    //
  end else begin
    interrupt_req_reg  <= interrupt_req_nxt;
    interrupt_type_reg <= interrupt_type_nxt;
    sync_op_req_reg    <= sync_op_req_nxt;
  end
end
//
////////////////////////////////////////

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                             ASSIGN OUTPUTS
/////////////////////////////////////////////////////////////////////////////

assign INTERRUPT_REQ_O    = interrupt_req_reg;
assign SYNC_OP_REQ_O      = sync_op_req_reg;
assign INTERRUPT_R2_SEL_O = INSTR_R2_SEL_I; // dispatch does not use R2

always @* begin
  if (interrupt_req_reg == 1'b0) begin
    INTERRUPT_IDATA_O        = INSTR_IDATA_I;
    INTERRUPT_AR_SEL_O       = INSTR_AR_SEL_I;
    INTERRUPT_R1_SEL_O       = INSTR_R1_SEL_I;
    INTERRUPT_INH_EN_O       = INSTR_INH_EN_I;
    INTERRUPT_DIRECT_EN_O    = INSTR_DIRECT_EN_I;
    INTERRUPT_STK_POSTBYTE_O = INSTR_STK_POSTBYTE_I;
    INTERRUPT_FLAGS_O        = INSTR_INTERRUPT_FLAGS_I;
    INTERRUPT_JUMP_TABLE_A_O = INSTR_JUMP_TABLE_A_I;
    INTERRUPT_JUMP_TABLE_B_O = INSTR_JUMP_TABLE_B_I;
  end else begin
    INTERRUPT_AR_SEL_O       = S;
    INTERRUPT_R1_SEL_O       = PC;
    INTERRUPT_INH_EN_O       = 1'b0;
    INTERRUPT_DIRECT_EN_O    = 1'b0;
    INTERRUPT_FLAGS_O        = interrupt_type_reg;
    INTERRUPT_JUMP_TABLE_A_O = INTERRUPT_ADDR;
    INTERRUPT_JUMP_TABLE_B_O = INTERRUPT_GO_VEC_ADDR;
    case (interrupt_type_reg)
      NMI_TYPE : begin INTERRUPT_IDATA_O = NMI_VEC;  INTERRUPT_STK_POSTBYTE_O = 8'hFF; end
      IRQ_TYPE : begin INTERRUPT_IDATA_O = IRQ_VEC;  INTERRUPT_STK_POSTBYTE_O = 8'hFF; end
      default  : begin INTERRUPT_IDATA_O = FIRQ_VEC; INTERRUPT_STK_POSTBYTE_O = 8'h81; end // FIRQ_TYPE
    endcase
  end
end

/////////////////////////////////////////////////////////////////////////////

endmodule
