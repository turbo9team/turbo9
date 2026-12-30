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
// Description: CISC to RISC Micro-Op generation block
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

module turbo9_uop_generator
(
  // Inputs: Clock & Reset
  input          RST_I,
  input          CLK_I,

  // Control Interface
  output         MICROCYCLE_START_O,
  output         NEXT_INSTR_REQ_O,
  input          STALL_MICROCYCLE_I,
  input          MICRO_SEQ_COND_I,

  // Interrupt Control
  input          IRQ_I,
  input          FIRQ_I,
  input          NMI_I,
  input          CCR_I_NXT_I,
  input          CCR_F_NXT_I,
  input          NMI_MSK_NXT_I,
  output         INTERRUPT_REQ_O,
  output         SYNC_OP_REQ_O,

  // Decoded Instruction                                        
  input  [15:0] INSTR_DATA_I,
  input         INSTR_DIRECT_EN_I,
  input         INSTR_INH_EN_I,
  input   [3:0] INSTR_R1_SEL_I,
  input   [3:0] INSTR_R2_SEL_I,
  input   [3:0] INSTR_AR_SEL_I,
  input   [7:0] INSTR_JUMP_TABLE_A_I,
  input   [7:0] INSTR_JUMP_TABLE_B_I,
  input   [3:0] INSTR_DATA_ALU_SAU_OP_I,
  input   [3:0] INSTR_BRANCH_SEL_I,
  input   [1:0] INSTR_INTERRUPT_FLAGS_I,
  input   [7:0] INSTR_STK_POSTBYTE_I,
  input   [3:0] INSTR_IDX_ADDR_ALU_REG_SEL_I,
  input         INSTR_IDX_ADDR_ALU_IND_EN_I,
  input   [3:0] INSTR_IDX_ADDR_ALU_OFFSET_SEL_I,
  input         INSTR_IDX_ADDR_ALU_EA_OP_I,
  input         INSTR_IDX_ADDR_ALU_Y_OP_I,

  // Micro-Op
  output  [1:0] UOP_MICRO_SEQ_OP_O,
  output  [7:0] UOP_MICRO_SEQ_BRANCH_ADDR_O,
  output  [3:0] UOP_DATA_ALU_A_SEL_O,
  output  [3:0] UOP_DATA_ALU_B_SEL_O,
  output  [3:0] UOP_DATA_ALU_WR_SEL_O,
  output  [3:0] UOP_ADDR_ALU_REG_SEL_O,
  output  [3:0] UOP_ADDR_ALU_OFFSET_SEL_O,
  output        UOP_ADDR_ALU_EA_OP_O,
  output        UOP_ADDR_ALU_EA_WR_EN_O,
  output        UOP_ADDR_ALU_Y_OP_O,
  output  [2:0] UOP_DATA_ALU_OP_O,
  output  [3:0] UOP_CCR_OP_O,
  output  [1:0] UOP_DATA_ALU_COND_SEL_O,
  output  [3:0] UOP_MICRO_SEQ_COND_SEL_O,
  output        UOP_MICRO_SEQ_COND_INV_O,
  output        UOP_WAIT_INTERRUPT_O,
  output  [1:0] UOP_DMEM_OP_O,
  output        UOP_DATA_WIDTH_O,
  output        UOP_DATA_ALU_SAU_EN_O,
  output  [3:0] UOP_DATA_ALU_SAU_OP_O,
  output        UOP_IDX_INDIRECT_EN_O,
  output  [2:0] UOP_BRANCH_SEL_O,
  output [15:0] UOP_DATA_O,
  output        UOP_DIRECT_EN_O,
  output  [7:0] UOP_JUMP_TABLE_B_O,
  output        UOP_STACK_DONE_O,
  output  [1:0] UOP_INTERRUPT_FLAGS_O
);


/////////////////////////////////////////////////////////////////////////////
//                             INTERNAL SIGNALS
/////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////// MICRO_SEQ_COND_SEL defines (turbo9_urtl.mac)
//
localparam  INTERRUPT_REQ_COND = 4'h7;

wire   [7:0] microcode_adr;   

//////////////////////////////////////// Interrupt Control
//
wire         interrupt_req;
wire         sync_op_req;
wire         jta_or_interrupt;
wire         interrupt_ack;
wire         next_instr_req;
wire         jta_micro_op;
wire  [15:0] instr_idata;
wire   [3:0] instr_ar_sel;
wire   [3:0] instr_r1_sel;
wire   [3:0] instr_r2_sel;
wire         instr_inh_en;
wire         instr_direct_en;
wire   [7:0] instr_stk_postbyte;
wire   [7:0] instr_jump_table_a;
wire   [7:0] instr_jump_table_b;
wire   [1:0] interrupt_flags;

//////////////////////////////////////// Microcode Control Vector Micro-Op Fields
//
wire  [1:0] cv_micro_seq_op;
reg   [1:0] uop_micro_seq_op_reg;
localparam  uop_micro_seq_op_rst = 2'h0; // INFO: JUMP to initialize pipeline reg after reset

wire  [7:0] cv_micro_seq_branch_addr;
reg   [7:0] uop_micro_seq_branch_addr_reg;
localparam  uop_micro_seq_branch_addr_rst = 8'h0; // INFO: addr = 0 to initialize pipeline reg after reset

wire  [3:0] cv_data_alu_a_sel;
wire  [3:0] data_alu_a_sel;
reg   [3:0] uop_data_alu_a_sel_reg;
localparam  uop_data_alu_a_sel_rst = 4'h0;

wire  [2:0] cv_data_alu_b_sel;
wire  [3:0] data_alu_b_sel;
reg   [3:0] uop_data_alu_b_sel_reg;
localparam  uop_data_alu_b_sel_rst = 4'h0;

wire  [3:0] cv_data_alu_wr_sel;
wire  [3:0] data_alu_wr_sel;
reg   [3:0] uop_data_alu_wr_sel_reg;
localparam  uop_data_alu_wr_sel_rst = 4'h0;

wire  [3:0] cv_addr_alu_reg_sel;
wire  [3:0] addr_alu_reg_sel;
reg   [3:0] uop_addr_alu_reg_sel_reg;
localparam  uop_addr_alu_reg_sel_rst = 4'h0;

wire  [3:0] addr_alu_offset_sel;
reg   [3:0] uop_addr_alu_offset_sel_reg;
localparam  uop_addr_alu_offset_sel_rst = 4'h0;

wire        addr_alu_ea_op;
reg         uop_addr_alu_ea_op_reg;
localparam  uop_addr_alu_ea_op_rst = 1'b0;

wire        addr_alu_ea_wr_en;
reg         uop_addr_alu_ea_wr_en_reg;
localparam  uop_addr_alu_ea_wr_en_rst = 1'b0;

wire        addr_alu_y_op;
reg         uop_addr_alu_y_op_reg;
localparam  uop_addr_alu_y_op_rst = 1'b0;

wire  [2:0] cv_data_alu_op;
reg   [2:0] uop_data_alu_op_reg;
localparam  uop_data_alu_op_rst = 3'h0;

wire  [3:0] cv_ccr_op;
reg   [3:0] uop_ccr_op_reg;
localparam  uop_ccr_op_rst = 4'h0;

wire  [1:0] cv_data_alu_cond_sel;
reg   [1:0] uop_data_alu_cond_sel_reg;
localparam  uop_data_alu_cond_sel_rst = 2'h0;

wire  [3:0] cv_micro_seq_cond_sel;
reg   [3:0] uop_micro_seq_cond_sel_reg;
localparam  uop_micro_seq_cond_sel_rst = 4'h0;  // INFO: FALSE, inverted below = TRUE after reset

wire        cv_micro_seq_cond_inv;
wire        micro_seq_cond_inv;
reg         uop_micro_seq_cond_inv_reg;
localparam  uop_micro_seq_cond_inv_rst = 1'b1;  // INFO: inverted FALSE keeps the reset JUMP unconditional

reg         uop_wait_interrupt_reg;              // CWAI wait word (IF_NOT INTERRUPT_REQ_COND)
localparam  uop_wait_interrupt_rst = 1'b0; // INFO: 0 so the first clock doesn't reload the reset IDATA/flags

wire  [1:0] cv_dmem_op;
wire  [1:0] dmem_op;
reg   [1:0] uop_dmem_op_reg;
localparam  uop_dmem_op_rst = 2'h0;

wire  [1:0] cv_stack_op;

wire  [2:0] cv_data_width_sel;
wire        data_width;
reg         uop_data_width_reg;
localparam  uop_data_width_rst = 1'b0;

wire        cv_data_alu_sau_en;
reg         uop_data_alu_sau_en_reg;
localparam  uop_data_alu_sau_en_rst = 1'b0;

reg   [3:0] uop_data_alu_sau_op_reg;
localparam  uop_data_alu_sau_op_rst = 4'h0;

wire        idx_indirect_en;
reg         uop_idx_indirect_en_reg;
localparam  uop_idx_indirect_en_rst = 1'b0;

wire        stack_done;
reg         uop_stack_done_reg;
localparam  uop_stack_done_rst = 1'b0; // INFO: not read until cond_sel = STACK_DONE (stk_postbyte $00 stops the RESET push)

wire  [2:0] branch_sel;
reg   [2:0] uop_branch_sel_reg;
localparam  uop_branch_sel_rst = 3'h0;


//////////////////////////////////////// Instruction Decoded Fields
//
reg   [15:0] uop_data_reg;
localparam   uop_data_rst = 16'hFFFE; // INFO: Reset Vector

reg          uop_direct_en_reg;
localparam   uop_direct_en_rst = 1'b0; // INFO: IDATA not DP-paged for the reset vector fetch

reg    [7:0] uop_jump_table_b_reg;
localparam   uop_jump_table_b_rst = 8'h04; // INFO: INTERRUPT_GO_VEC (keep in sync with turbo9_urtl.asm, interrupt_ctrl)

reg    [1:0] uop_interrupt_flags_reg;
localparam   uop_interrupt_flags_rst = 2'h0; // INFO: set the following on RESET: IF_11o1oooo

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                                LOGIC
/////////////////////////////////////////////////////////////////////////////


  //////////////////////////////////////// Microsequencer
  turbo9_microsequencer I_turbo9_microsequencer
  (
    // Inputs: Clock & Reset
    .RST_I                    (RST_I                         ),
    .CLK_I                    (CLK_I                         ),
    // Inputs                                              
    .STALL_MICROCYCLE_I       (STALL_MICROCYCLE_I            ),
    .CONDITION_I              (MICRO_SEQ_COND_I              ),
    .MICRO_SEQ_OP_I           (uop_micro_seq_op_reg          ),
    .MICRO_SEQ_BRANCH_ADDR_I  (uop_micro_seq_branch_addr_reg ),
    .JUMP_TABLE_A_I           (instr_jump_table_a            ),
    .JUMP_TABLE_B_I           (uop_jump_table_b_reg          ),
    // Outputs                                           
    .MICROCYCLE_START_O       (MICROCYCLE_START_O            ),
    .MICROCODE_ADR_O          (microcode_adr                 ),
    .JTA_MICRO_OP_O           (jta_micro_op                  )
  );

  //////////////////////////////////////// Instruction Boundary
  //
  assign next_instr_req =  jta_micro_op                          & ~interrupt_req; // decode: next instr
  assign interrupt_ack  = (jta_micro_op | uop_wait_interrupt_reg) &  interrupt_req; // dispatch or CWAI wake, no decode ACK

  //////////////////////////////////////// Interrupt Control
  //
  turbo9_interrupt_ctrl I_turbo9_interrupt_ctrl
  (
    // Inputs: Clock & Reset
    .RST_I                    (RST_I                         ),
    .CLK_I                    (CLK_I                         ),
    .STALL_MICROCYCLE_I       (STALL_MICROCYCLE_I            ),
    // Inputs: Interrupt pins
    .IRQ_I                    (IRQ_I                         ),
    .FIRQ_I                   (FIRQ_I                        ),
    .NMI_I                    (NMI_I                         ),
    // Inputs: CPU state
    .CCR_I_NXT_I              (CCR_I_NXT_I                   ),
    .CCR_F_NXT_I              (CCR_F_NXT_I                   ),
    .NMI_MSK_NXT_I            (NMI_MSK_NXT_I                 ),
    .INTERRUPT_ACK_I          (interrupt_ack                 ),
    // From Instruction Pre-decode
    .INSTR_INTERRUPT_FLAGS_I  (INSTR_INTERRUPT_FLAGS_I       ),
    .INSTR_IDATA_I            (INSTR_DATA_I                  ),
    .INSTR_AR_SEL_I           (INSTR_AR_SEL_I                ),
    .INSTR_R1_SEL_I           (INSTR_R1_SEL_I                ),
    .INSTR_R2_SEL_I           (INSTR_R2_SEL_I                ),
    .INSTR_INH_EN_I           (INSTR_INH_EN_I                ),
    .INSTR_DIRECT_EN_I        (INSTR_DIRECT_EN_I             ),
    .INSTR_STK_POSTBYTE_I     (INSTR_STK_POSTBYTE_I          ),
    .INSTR_JUMP_TABLE_A_I     (INSTR_JUMP_TABLE_A_I          ),
    .INSTR_JUMP_TABLE_B_I     (INSTR_JUMP_TABLE_B_I          ),
    // Outputs
    .INTERRUPT_REQ_O          (interrupt_req                 ),
    .SYNC_OP_REQ_O            (sync_op_req                   ),
    .INTERRUPT_IDATA_O        (instr_idata                   ),
    .INTERRUPT_AR_SEL_O       (instr_ar_sel                  ),
    .INTERRUPT_R1_SEL_O       (instr_r1_sel                  ),
    .INTERRUPT_R2_SEL_O       (instr_r2_sel                  ),
    .INTERRUPT_INH_EN_O       (instr_inh_en                  ),
    .INTERRUPT_DIRECT_EN_O    (instr_direct_en               ),
    .INTERRUPT_STK_POSTBYTE_O (instr_stk_postbyte            ),
    .INTERRUPT_JUMP_TABLE_A_O (instr_jump_table_a            ),
    .INTERRUPT_JUMP_TABLE_B_O (instr_jump_table_b            ),
    .INTERRUPT_FLAGS_O        (interrupt_flags               )
  );

  //////////////////////////////////////// Microcode
  turbo9_urtl_microcode I_turbo9_urtl_microcode
  (
    // Inputs:
    .MICROCODE_ADR_I            (microcode_adr            ),
                                                            
    // Control Vectors
    .CV_MICRO_SEQ_OP_O          (cv_micro_seq_op          ),
    .CV_MICRO_SEQ_BRANCH_ADDR_O (cv_micro_seq_branch_addr ),
    .CV_DATA_ALU_A_SEL_O        (cv_data_alu_a_sel        ),
    .CV_DATA_ALU_B_SEL_O        (cv_data_alu_b_sel        ),
    .CV_DATA_ALU_WR_SEL_O       (cv_data_alu_wr_sel       ),
    .CV_ADDR_ALU_REG_SEL_O      (cv_addr_alu_reg_sel      ),
    .CV_DATA_ALU_OP_O           (cv_data_alu_op           ),
    .CV_DATA_WIDTH_SEL_O        (cv_data_width_sel        ),
    .CV_DATA_ALU_SAU_EN_O       (cv_data_alu_sau_en       ),
    .CV_CCR_OP_O                (cv_ccr_op                ),
    .CV_DATA_ALU_COND_SEL_O     (cv_data_alu_cond_sel     ),
    .CV_MICRO_SEQ_COND_SEL_O    (cv_micro_seq_cond_sel    ),
    .CV_MICRO_SEQ_COND_INV_O    (cv_micro_seq_cond_inv    ),
    .CV_DMEM_OP_O               (cv_dmem_op               ),
    .CV_STACK_OP_O              (cv_stack_op              )
  );

  //////////////////////////////////////// Register Control
  turbo9_reg_addr_ctrl I_turbo9_reg_addr_ctrl
  (
    // Inputs: Clock & Reset
    .RST_I                           (RST_I                          ),
    .CLK_I                           (CLK_I                          ),
    //                                              
    // Stall & JTA micro-op
    .STALL_MICROCYCLE_I              (STALL_MICROCYCLE_I             ),
    .JTA_MICRO_OP_I                  (jta_micro_op                   ),
    //
    // Instrution Decoded Controls
    .INSTR_INH_EN_I                  (instr_inh_en                   ),
    .INSTR_R1_SEL_I                  (instr_r1_sel                   ),
    .INSTR_R2_SEL_I                  (instr_r2_sel                   ),
    .INSTR_AR_SEL_I                  (instr_ar_sel                   ),
    .INSTR_STK_POSTBYTE_I            (instr_stk_postbyte             ),
    .INSTR_IDX_ADDR_ALU_REG_SEL_I    (INSTR_IDX_ADDR_ALU_REG_SEL_I   ),
    .INSTR_IDX_ADDR_ALU_IND_EN_I     (INSTR_IDX_ADDR_ALU_IND_EN_I    ),
    .INSTR_IDX_ADDR_ALU_OFFSET_SEL_I (INSTR_IDX_ADDR_ALU_OFFSET_SEL_I),
    .INSTR_IDX_ADDR_ALU_EA_OP_I      (INSTR_IDX_ADDR_ALU_EA_OP_I     ),
    .INSTR_IDX_ADDR_ALU_Y_OP_I       (INSTR_IDX_ADDR_ALU_Y_OP_I      ),
    .INSTR_BRANCH_SEL_I              (INSTR_BRANCH_SEL_I             ),
    //
    // Control Vector Register Selects
    .CV_DATA_WIDTH_SEL_I             (cv_data_width_sel              ),
    .CV_DATA_ALU_A_SEL_I             (cv_data_alu_a_sel              ),
    .CV_DATA_ALU_B_SEL_I             (cv_data_alu_b_sel              ),
    .CV_DATA_ALU_WR_SEL_I            (cv_data_alu_wr_sel             ),
    .CV_ADDR_ALU_REG_SEL_I           (cv_addr_alu_reg_sel            ),
    .CV_DMEM_OP_I                    (cv_dmem_op                     ),
    .CV_STACK_OP_I                   (cv_stack_op                    ),
    .CV_MICRO_SEQ_COND_SEL_I         (cv_micro_seq_cond_sel          ),
    .CV_MICRO_SEQ_COND_INV_I         (cv_micro_seq_cond_inv          ),
    //
    // Data ALU 
    .DATA_WIDTH_O                    (data_width                     ),
    .DATA_ALU_A_SEL_O                (data_alu_a_sel                 ),
    .DATA_ALU_B_SEL_O                (data_alu_b_sel                 ),
    .DATA_ALU_WR_SEL_O               (data_alu_wr_sel                ),
    //
    // Address ALU 
    .ADDR_ALU_REG_SEL_O              (addr_alu_reg_sel               ),
    .ADDR_ALU_OFFSET_SEL_O           (addr_alu_offset_sel            ),
    .ADDR_ALU_EA_WR_EN_O             (addr_alu_ea_wr_en              ),
    .ADDR_ALU_EA_OP_O                (addr_alu_ea_op                 ),
    .ADDR_ALU_Y_OP_O                 (addr_alu_y_op                  ),
    //
    // Other
    .DMEM_OP                         (dmem_op                        ),
    .IDX_INDIRECT_EN_O               (idx_indirect_en                ),
    .BRANCH_SEL_O                    (branch_sel                     ),
    .MICRO_SEQ_COND_INV_O            (micro_seq_cond_inv             ),
    .STACK_DONE_O                    (stack_done                     )
  );
/////////////////////////////////////////////////////////////////////////////
//                          MICRO-OPERATION REGISTER
/////////////////////////////////////////////////////////////////////////////
//
`ifdef TURBO9_RTL_SYNC_RESET
always @(posedge CLK_I) begin
`else
always @(posedge CLK_I, posedge RST_I) begin
`endif
  if (RST_I) begin
    //
`ifdef TURBO9_RTL_MIN_RESET 
    uop_micro_seq_op_reg          <= uop_micro_seq_op_rst;           // INFO: RESET_YES Jump to branch_addr = 00
    uop_micro_seq_branch_addr_reg <= uop_micro_seq_branch_addr_rst;  // INFO: RESET_YES branch_addr = 00
    uop_data_alu_a_sel_reg        <= uop_data_alu_a_sel_rst;         // INFO: RESET_YES Needed for stall logic on startup
    uop_data_alu_b_sel_reg        <= uop_data_alu_b_sel_rst;         // INFO: RESET_YES Needed for stall logic on startup
    // uop_data_alu_wr_sel_reg       <= uop_data_alu_wr_sel_rst;     // INFO: RESET_NO
    uop_addr_alu_reg_sel_reg      <= uop_addr_alu_reg_sel_rst;       // INFO: RESET_YES Needed for stall logic on startup
    // uop_addr_alu_offset_sel_reg   <= uop_addr_alu_offset_sel_rst; // INFO: RESET_NO
    // uop_addr_alu_ea_op_reg        <= uop_addr_alu_ea_op_rst;      // INFO: RESET_NO
    // uop_addr_alu_ea_wr_en_reg     <= uop_addr_alu_ea_wr_en_rst;   // INFO: RESET_NO
    // uop_addr_alu_y_op_reg         <= uop_addr_alu_y_op_rst;       // INFO: RESET_NO
    // uop_data_alu_op_reg           <= uop_data_alu_op_rst;         // INFO: RESET_NO
    // uop_ccr_op_reg                <= uop_ccr_op_rst;              // INFO: RESET_NO
    // uop_data_alu_cond_sel_reg     <= uop_data_alu_cond_sel_rst;   // INFO: RESET_NO
    uop_micro_seq_cond_sel_reg    <= uop_micro_seq_cond_sel_rst;     // INFO: RESET_YES Unconditional jump
    uop_micro_seq_cond_inv_reg    <= uop_micro_seq_cond_inv_rst;     // INFO: RESET_YES Unconditional jump
    uop_wait_interrupt_reg        <= uop_wait_interrupt_rst;         // INFO: RESET_YES keeps the reset IDATA/flags (gates their reload)
    uop_dmem_op_reg               <= uop_dmem_op_rst;                // INFO: RESET_YES Needed for stall logic on startup
    // uop_data_width_reg            <= uop_data_width_rst;          // INFO: RESET_NO
    // uop_data_alu_sau_en_reg       <= uop_data_alu_sau_en_rst;     // INFO: RESET_NO
    uop_stack_done_reg            <= uop_stack_done_rst;             // INFO: RESET_YES not read until cond_sel = STACK_DONE, RESET_NO candidate
    //
    uop_data_reg                  <= uop_data_rst;                   // INFO: RESET_YES Reset Vector Address
    uop_direct_en_reg             <= uop_direct_en_rst;              // INFO: RESET_YES IDATA DIRECT_EN mux needs it for the reset vector fetch
    uop_jump_table_b_reg          <= uop_jump_table_b_rst;           // INFO: RESET_YES RESET exits INTERRUPT via JUMP_TABLE_B
    // uop_data_alu_sau_op_reg       <= uop_data_alu_sau_op_rst;     // INFO: RESET_NO
    // uop_branch_sel_reg            <= uop_branch_sel_rst;          // INFO: RESET_NO
    // uop_idx_indirect_en_reg       <= uop_idx_indirect_en_rst;     // INFO: RESET_NO
    uop_interrupt_flags_reg       <= uop_interrupt_flags_rst;        // INFO: RESET_YES set the following on RESET: IF_11o1oooo
`else
    uop_micro_seq_op_reg          <= uop_micro_seq_op_rst;
    uop_micro_seq_branch_addr_reg <= uop_micro_seq_branch_addr_rst;
    uop_data_alu_a_sel_reg        <= uop_data_alu_a_sel_rst;
    uop_data_alu_b_sel_reg        <= uop_data_alu_b_sel_rst;
    uop_data_alu_wr_sel_reg       <= uop_data_alu_wr_sel_rst;
    uop_addr_alu_reg_sel_reg      <= uop_addr_alu_reg_sel_rst;
    uop_addr_alu_offset_sel_reg   <= uop_addr_alu_offset_sel_rst;
    uop_addr_alu_ea_op_reg        <= uop_addr_alu_ea_op_rst;
    uop_addr_alu_ea_wr_en_reg     <= uop_addr_alu_ea_wr_en_rst;
    uop_addr_alu_y_op_reg         <= uop_addr_alu_y_op_rst;
    uop_data_alu_op_reg           <= uop_data_alu_op_rst;
    uop_ccr_op_reg                <= uop_ccr_op_rst;
    uop_data_alu_cond_sel_reg     <= uop_data_alu_cond_sel_rst;
    uop_micro_seq_cond_sel_reg    <= uop_micro_seq_cond_sel_rst;
    uop_micro_seq_cond_inv_reg    <= uop_micro_seq_cond_inv_rst;
    uop_wait_interrupt_reg        <= uop_wait_interrupt_rst;
    uop_dmem_op_reg               <= uop_dmem_op_rst;
    uop_data_width_reg            <= uop_data_width_rst;
    uop_data_alu_sau_en_reg       <= uop_data_alu_sau_en_rst;
    uop_stack_done_reg            <= uop_stack_done_rst;
    //
    uop_data_reg                  <= uop_data_rst;
    uop_direct_en_reg             <= uop_direct_en_rst;
    uop_jump_table_b_reg          <= uop_jump_table_b_rst;
    uop_data_alu_sau_op_reg       <= uop_data_alu_sau_op_rst;
    uop_branch_sel_reg            <= uop_branch_sel_rst;
    uop_idx_indirect_en_reg       <= uop_idx_indirect_en_rst;
    uop_interrupt_flags_reg       <= uop_interrupt_flags_rst;
`endif
    //
  end else begin
    if (~STALL_MICROCYCLE_I) begin
      //
      uop_micro_seq_op_reg          <= cv_micro_seq_op;
      uop_micro_seq_branch_addr_reg <= cv_micro_seq_branch_addr;
      uop_data_alu_a_sel_reg        <= data_alu_a_sel;
      uop_data_alu_b_sel_reg        <= data_alu_b_sel;
      uop_data_alu_wr_sel_reg       <= data_alu_wr_sel;
      uop_addr_alu_reg_sel_reg      <= addr_alu_reg_sel;
      uop_addr_alu_offset_sel_reg   <= addr_alu_offset_sel;
      uop_addr_alu_ea_op_reg        <= addr_alu_ea_op;
      uop_addr_alu_ea_wr_en_reg     <= addr_alu_ea_wr_en;
      uop_addr_alu_y_op_reg         <= addr_alu_y_op;
      uop_data_alu_op_reg           <= cv_data_alu_op;
      uop_ccr_op_reg                <= cv_ccr_op;
      uop_data_alu_cond_sel_reg     <= cv_data_alu_cond_sel;
      uop_micro_seq_cond_sel_reg    <= cv_micro_seq_cond_sel;
      uop_micro_seq_cond_inv_reg    <= micro_seq_cond_inv;
      uop_wait_interrupt_reg        <= (cv_micro_seq_cond_sel == INTERRUPT_REQ_COND);
      uop_dmem_op_reg               <= dmem_op;
      uop_data_width_reg            <= data_width;
      uop_data_alu_sau_en_reg       <= cv_data_alu_sau_en;
      uop_stack_done_reg            <= stack_done;
      uop_branch_sel_reg            <= branch_sel;
      //
      // INFO: Fields load on jta_micro_op & ~STALL, not on decode's
      // next_instr_ack: decode stalls any REQ it does not ACK, so this is the
      // ACK or an interrupt dispatch. NXT_PC stays on next_instr_ack.
      if (jta_micro_op) begin
        //
        uop_direct_en_reg       <= instr_direct_en;
        uop_jump_table_b_reg    <= instr_jump_table_b;
        uop_data_alu_sau_op_reg <= INSTR_DATA_ALU_SAU_OP_I;
        uop_idx_indirect_en_reg <= idx_indirect_en;
        //
      end
      //
      if (jta_micro_op || uop_wait_interrupt_reg) begin
        //
        uop_interrupt_flags_reg <= interrupt_flags;
        uop_data_reg            <= instr_idata;
        //
      end
    end
  end
end
//
/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                            ASSIGN OUPUTS
/////////////////////////////////////////////////////////////////////////////
//
//
assign  UOP_MICRO_SEQ_OP_O          = uop_micro_seq_op_reg;         
assign  UOP_MICRO_SEQ_BRANCH_ADDR_O = uop_micro_seq_branch_addr_reg;
assign  UOP_DATA_ALU_A_SEL_O        = uop_data_alu_a_sel_reg;       
assign  UOP_DATA_ALU_B_SEL_O        = uop_data_alu_b_sel_reg;       
assign  UOP_DATA_ALU_WR_SEL_O       = uop_data_alu_wr_sel_reg;      
assign  UOP_ADDR_ALU_REG_SEL_O      = uop_addr_alu_reg_sel_reg;     
assign  UOP_ADDR_ALU_OFFSET_SEL_O   = uop_addr_alu_offset_sel_reg;  
assign  UOP_ADDR_ALU_EA_OP_O        = uop_addr_alu_ea_op_reg;       
assign  UOP_ADDR_ALU_EA_WR_EN_O     = uop_addr_alu_ea_wr_en_reg;    
assign  UOP_ADDR_ALU_Y_OP_O         = uop_addr_alu_y_op_reg;        
assign  UOP_DATA_ALU_OP_O           = uop_data_alu_op_reg;          
assign  UOP_CCR_OP_O                = uop_ccr_op_reg;               
assign  UOP_DATA_ALU_COND_SEL_O     = uop_data_alu_cond_sel_reg;    
assign  UOP_MICRO_SEQ_COND_SEL_O    = uop_micro_seq_cond_sel_reg;   
assign  UOP_MICRO_SEQ_COND_INV_O    = uop_micro_seq_cond_inv_reg;
assign  UOP_WAIT_INTERRUPT_O        = uop_wait_interrupt_reg;
assign  UOP_DMEM_OP_O               = uop_dmem_op_reg;              
assign  UOP_DATA_WIDTH_O            = uop_data_width_reg;
assign  UOP_DATA_ALU_SAU_EN_O       = uop_data_alu_sau_en_reg;
assign  UOP_DATA_ALU_SAU_OP_O       = uop_data_alu_sau_op_reg;
assign  UOP_IDX_INDIRECT_EN_O       = uop_idx_indirect_en_reg;      
assign  UOP_BRANCH_SEL_O            = uop_branch_sel_reg;           
assign  UOP_DATA_O                  = uop_data_reg;                 
assign  UOP_DIRECT_EN_O             = uop_direct_en_reg;            
assign  UOP_JUMP_TABLE_B_O          = uop_jump_table_b_reg;         
assign  UOP_STACK_DONE_O            = uop_stack_done_reg;
assign  UOP_INTERRUPT_FLAGS_O       = uop_interrupt_flags_reg;
assign  INTERRUPT_REQ_O             = interrupt_req;
assign  SYNC_OP_REQ_O               = sync_op_req;
assign  NEXT_INSTR_REQ_O            = next_instr_req;
//
/////////////////////////////////////////////////////////////////////////////


endmodule

