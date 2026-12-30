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
// Description: Condition Code Register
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

module turbo9_ccr // Down on the corner, out in the street.
(
  // Inputs: Clock & Reset
  input         RST_I,
  input         CLK_I,
  input         STALL_MICROCYCLE_I,

  // Inputs
  input   [3:0] CCR_OP_I,
  input   [3:0] MICRO_SEQ_COND_SEL_I,
  input         MICRO_SEQ_COND_INV_I,
  input   [2:0] BRANCH_SEL_I,
  input         STACK_DONE_I,
  input         IDX_INDIRECT_EN_I,
  input         DATA_WIDTH_I,
              
  input   [1:0] INTERRUPT_FLAGS_I,
  input   [4:0] DATA_ALU_FLAGS_I,
  input         DATA_ALU_SAU_DONE_I,
  input         INTERRUPT_REQ_I,
  input         SYNC_OP_REQ_I,
                                
  input         RA_S_WR_EN_I,
  input         RA_CCR_WR_EN_I,
  input   [7:0] RA_CCR_WR_DATA_I,
  output  [7:0] RA_CCR_RD_DATA_O,
                     
  // Outputs
  output  [4:0] CCR_FLAGS_O,
  output        CCR_F_NXT_O,
  output        CCR_I_NXT_O,
  output        NMI_MSK_NXT_O,
  output        MICRO_SEQ_COND_O
                                  
);

/////////////////////////////////////////////////////////////////////////////
//                             INTERNAL SIGNALS
/////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////// CCR_OP_I defines
//
//             EFHINZVC
localparam  OP_oooooooo = 4'h0;
localparam  OP_oooooXoo = 4'h1;
localparam  OP_ooooXXXX = 4'h2;
localparam  OP_ooooXXXo = 4'h3;
localparam  OP_ooXoXXXX = 4'h4;
localparam  OP_ooooXXoX = 4'h5;
localparam  OP_Xooooooo = 4'h6;
localparam  OP_oXoXoooo = 4'h7;
localparam  OP_XXXXXXXX = 4'h8; // CCR_OP_I[3] is one hot decoded

localparam  IF_11o1oooo = 2'h0; 
localparam  IF_1oo1oooo = 2'h1;
localparam  IF_01o1oooo = 2'h2;
localparam  IF_1ooooooo = 2'h3;

//////////////////////////////////////// MICRO_SEQ_COND_SEL_I defines
//
localparam  FALSE         = 4'h0;
localparam  INDIRECT      = 4'h1;
localparam  STACK_DONE    = 4'h2;
localparam  SAU_DONE      = 4'h3;
localparam  E_SET         = 4'h4;
localparam  SYNC_OP_REQ   = 4'h5;
localparam  INTERRUPT_REQ = 4'h7;
localparam  BRANCH_COND   = 4'h8; // Partial decode, bit 3

//////////////////////////////////////// BRANCH_SEL_I defines
//
localparam  BRA_NOT_BRN = 3'h0;
localparam  BHI_NOT_BLS = 3'h1; 
localparam  BCC_NOT_BCS = 3'h2;  // BHS_NOT_BLO
localparam  BNE_NOT_BEQ = 3'h3; 
localparam  BVC_NOT_BVS = 3'h4; 
localparam  BPL_NOT_BMI = 3'h5; 
localparam  BGE_NOT_BLT = 3'h6; 
localparam  BGT_NOT_BLE = 3'h7; 

reg micro_seq_cond;
//
////////////////////////////////////////


//////////////////////////////////////// Internal CCR Signals
//
wire    alu_c;       // Carry
wire    alu_v;       // Overflow
wire    alu_z;       // Zero
wire    alu_n;       // Negative
wire    alu_h;       // Half Carry
wire    masked_h;    // Half Carry masked for 16bit operations
                    
reg     c_reg, c_nxt;       // Carry
reg     v_reg, v_nxt;       // Overflow
reg     z_reg, z_nxt;       // Zero
reg     n_reg, n_nxt;       // Negative
reg     i_reg, i_nxt;       // IRQ Interrupt Mask
reg     h_reg, h_nxt;       // Half Carry
reg     f_reg, f_nxt;       // Fast Interrupt Mask
reg     e_reg, e_nxt;       // Entire State on Stack
reg     nmi_msk_reg;        // NMI Mask (not in CC, not stacked)
wire    nmi_msk_nxt;

localparam  c_rst       = 1'b0;
localparam  v_rst       = 1'b0;
localparam  z_rst       = 1'b0;
localparam  n_rst       = 1'b0;
localparam  i_rst       = 1'b1;
localparam  h_rst       = 1'b0;
localparam  f_rst       = 1'b1;
localparam  e_rst       = 1'b0;
localparam  nmi_msk_rst = 1'b1; // INFO: NMI disarmed until the first write to S
                   
//
////////////////////////////////////////

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                                   LOGIC
/////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////// ALU Flag Input
//
assign alu_h      = DATA_ALU_FLAGS_I[4];
assign alu_n      = DATA_ALU_FLAGS_I[3];
assign alu_z      = DATA_ALU_FLAGS_I[2];
assign alu_v      = DATA_ALU_FLAGS_I[1];
assign alu_c      = DATA_ALU_FLAGS_I[0];
//
assign masked_h = DATA_WIDTH_I ? alu_h : h_reg; // masked for 16bit operations
//
////////////////////////////////////////

//////////////////////////////////////// Condition Code Register Logic
//
always @* begin

  // Defaults
  c_nxt =  c_reg;
  v_nxt =  v_reg;
  z_nxt =  z_reg;
  n_nxt =  n_reg;
  i_nxt =  i_reg;
  h_nxt =  h_reg;
  f_nxt =  f_reg;
  e_nxt =  e_reg;

  if (CCR_OP_I[3] & RA_CCR_WR_EN_I) begin // OP_XXXXXXXX one hot  FIXME: push this logic into the decode stage
    c_nxt =  RA_CCR_WR_DATA_I[0];
    v_nxt =  RA_CCR_WR_DATA_I[1];
    z_nxt =  RA_CCR_WR_DATA_I[2];
    n_nxt =  RA_CCR_WR_DATA_I[3];
    i_nxt =  RA_CCR_WR_DATA_I[4];
    h_nxt =  RA_CCR_WR_DATA_I[5];
    f_nxt =  RA_CCR_WR_DATA_I[6];
    e_nxt =  RA_CCR_WR_DATA_I[7];
  end else begin 
    //unique case (CCR_OP_I) // TODO: optimize logic
    case ({1'b0, CCR_OP_I[2:0]})
      OP_oooooooo : begin
        // c_nxt =  alu_c;
        // v_nxt =  alu_v;
        // z_nxt =  alu_z;
        // n_nxt =  alu_n;
        // i_nxt =  1'b0;
        // h_nxt =  masked_h;
        // f_nxt =  1'b0;
        // e_nxt =  1'b0;
      end
      OP_oooooXoo : begin
        // c_nxt =  alu_c;
        // v_nxt =  alu_v;
        z_nxt =  alu_z;
        // n_nxt =  alu_n;
        // i_nxt =  1'b0;
        // h_nxt =  masked_h;
        // f_nxt =  1'b0;
        // e_nxt =  1'b0;
      end
      OP_ooooXXXX : begin
        c_nxt =  alu_c;
        v_nxt =  alu_v;
        z_nxt =  alu_z;
        n_nxt =  alu_n;
        // i_nxt =  1'b0;
        // h_nxt =  masked_h;
        // f_nxt =  1'b0;
        // e_nxt =  1'b0;
      end
      OP_ooooXXXo : begin
        // c_nxt =  alu_c;
        v_nxt =  alu_v;
        z_nxt =  alu_z;
        n_nxt =  alu_n;
        // i_nxt =  1'b0;
        // h_nxt =  masked_h;
        // f_nxt =  1'b0;
        // e_nxt =  1'b0;
      end
      OP_ooXoXXXX : begin
        c_nxt =  alu_c;
        v_nxt =  alu_v;
        z_nxt =  alu_z;
        n_nxt =  alu_n;
        // i_nxt =  1'b0;
        h_nxt = masked_h;
        // f_nxt =  1'b0;
        // e_nxt =  1'b0;
      end
      OP_ooooXXoX : begin
        c_nxt =  alu_c;
        // v_nxt =  alu_v;
        z_nxt =  alu_z;
        n_nxt =  alu_n;
        // i_nxt =  1'b0;
        // h_nxt =  masked_h;
        // f_nxt =  1'b0;
        // e_nxt =  1'b0;
      end
      OP_Xooooooo : begin
        case (INTERRUPT_FLAGS_I)
          IF_11o1oooo : begin
            // i_nxt =  1'b0;
            // h_nxt =  masked_h;
            // f_nxt =  1'b0;
            e_nxt =  1'b1;
          end
          IF_1oo1oooo : begin
            // i_nxt =  1'b0;
            // h_nxt =  masked_h;
            // f_nxt =  1'b0;
            e_nxt =  1'b1;
          end
          IF_01o1oooo : begin
            // i_nxt =  1'b0;
            // h_nxt =  masked_h;
            // f_nxt =  1'b0;
            e_nxt =  1'b0;
          end
          default : begin // IF_1ooooooo : begin
            // i_nxt =  1'b0;
            // h_nxt =  masked_h;
            // f_nxt =  1'b0;
            e_nxt =  1'b1;
          end
        endcase
      end
      default : begin // OP_oXoXoooo : begin
        case (INTERRUPT_FLAGS_I)
          IF_11o1oooo : begin
            i_nxt =  1'b1;
            // h_nxt =  masked_h;
            f_nxt =  1'b1;
            // e_nxt =  1'b1;
          end
          IF_1oo1oooo : begin
            i_nxt =  1'b1;
            // h_nxt =  masked_h;
            // f_nxt =  1'b1;
            // e_nxt =  1'b1;
          end
          IF_01o1oooo : begin
            i_nxt =  1'b1;
            // h_nxt =  masked_h;
            f_nxt =  1'b1;
            // e_nxt =  1'b0;
          end
          default : begin // IF_1ooooooo : begin
            // i_nxt =  1'b1;
            // h_nxt =  masked_h;
            // f_nxt =  1'b1;
            // e_nxt =  1'b1;
          end
        endcase
      end
    endcase
  end
end
//
////////////////////////////////////////


//////////////////////////////////////// NMI Mask
//
// Same polarity as I/F (1 = masked). Set by reset, cleared by the first
// write to S, never set again.
assign nmi_msk_nxt = nmi_msk_reg & ~RA_S_WR_EN_I;
//
////////////////////////////////////////


//////////////////////////////////////// Condition Code Register
//
`ifdef TURBO9_RTL_SYNC_RESET
always @(posedge CLK_I) begin
`else
always @(posedge CLK_I, posedge RST_I) begin
`endif
  if (RST_I) begin
    //
`ifdef TURBO9_RTL_MIN_RESET 
    // c_reg       <= c_rst;       // INFO: RESET_NO
    // v_reg       <= v_rst;       // INFO: RESET_NO
    // z_reg       <= z_rst;       // INFO: RESET_NO
    // n_reg       <= n_rst;       // INFO: RESET_NO
    // i_reg       <= i_rst;       // INFO: RESET_NO set by the RESET INTERRUPT routine (IF_11o1oooo)
    // h_reg       <= h_rst;       // INFO: RESET_NO
    // f_reg       <= f_rst;       // INFO: RESET_NO set by the RESET INTERRUPT routine (IF_11o1oooo)
    // e_reg       <= e_rst;       // INFO: RESET_NO set by the RESET INTERRUPT routine (IF_11o1oooo)
    nmi_msk_reg    <= nmi_msk_rst; // INFO: RESET_YES NMI disarmed until the first write to S
`else
    c_reg          <= c_rst;
    v_reg          <= v_rst;
    z_reg          <= z_rst;
    n_reg          <= n_rst;
    i_reg          <= i_rst;
    h_reg          <= h_rst;
    f_reg          <= f_rst;
    e_reg          <= e_rst;
    nmi_msk_reg    <= nmi_msk_rst;
`endif
    //
  end else begin
    if (STALL_MICROCYCLE_I == 1'b0) begin
      c_reg <=  c_nxt;
      v_reg <=  v_nxt;
      z_reg <=  z_nxt;
      n_reg <=  n_nxt;
      i_reg <=  i_nxt;
      h_reg <=  h_nxt;
      f_reg <=  f_nxt;
      e_reg <=  e_nxt;
      nmi_msk_reg <=  nmi_msk_nxt;
    end
  end
end
//
////////////////////////////////////////


//////////////////////////////////////// Microsquencer Condition Select Logic
//
//wire bra_sig = ~(1'b0);
//wire brn_sig =  (1'b0);
wire bra_not_brn_sig = ~(1'b0);
//
//wire bhi_sig = ~(c_reg | z_reg);
//wire bls_sig =  (c_reg | z_reg);
wire bhi_not_bls_sig = ~(c_reg | z_reg);
//
//wire bcc_sig = ~(c_reg); // bhs_sig
//wire bcs_sig =  (c_reg); // blo_sig
wire bcc_not_bcs_sig = ~(c_reg); // bhs_not_blo_sig
//
//wire bne_sig = ~(z_reg);
//wire beq_sig =  (z_reg);
wire bne_not_beq_sig = ~(z_reg);
//
//wire bvc_sig = ~(v_reg);
//wire bvs_sig =  (v_reg);
wire bvc_not_bvs_sig = ~(v_reg);
//
//wire bpl_sig = ~(n_reg);
//wire bmi_sig =  (n_reg);
wire bpl_not_bmi_sig = ~(n_reg);
//
//wire bge_sig = ~(n_reg ^ v_reg);
//wire blt_sig =  (n_reg ^ v_reg);
wire bge_not_blt_sig = ~(n_reg ^ v_reg);
//
//wire bgt_sig = ~(z_reg | (n_reg ^ v_reg));
//wire ble_sig =  (z_reg | (n_reg ^ v_reg));
wire bgt_not_ble_sig = ~(z_reg | (n_reg ^ v_reg));

always @* begin
  if (MICRO_SEQ_COND_SEL_I[3]) begin //INFO: Partial decode BRANCH_COND
    case (BRANCH_SEL_I)
      BRA_NOT_BRN : micro_seq_cond = bra_not_brn_sig;
      BHI_NOT_BLS : micro_seq_cond = bhi_not_bls_sig;
      BCC_NOT_BCS : micro_seq_cond = bcc_not_bcs_sig; // bhs_not_blo_sig
      BNE_NOT_BEQ : micro_seq_cond = bne_not_beq_sig;
      BVC_NOT_BVS : micro_seq_cond = bvc_not_bvs_sig;
      BPL_NOT_BMI : micro_seq_cond = bpl_not_bmi_sig;
      BGE_NOT_BLT : micro_seq_cond = bge_not_blt_sig;
      BGT_NOT_BLE : micro_seq_cond = bgt_not_ble_sig;
    endcase
  end else begin
    case (MICRO_SEQ_COND_SEL_I[2:0])
      FALSE[2:0]       : micro_seq_cond = 1'b0;
      INDIRECT[2:0]    : micro_seq_cond = IDX_INDIRECT_EN_I;
      STACK_DONE[2:0]  : micro_seq_cond = STACK_DONE_I;
      SAU_DONE[2:0]    : micro_seq_cond = DATA_ALU_SAU_DONE_I;
      E_SET[2:0]       : micro_seq_cond = e_reg;
      SYNC_OP_REQ[2:0] : micro_seq_cond = SYNC_OP_REQ_I;
      default          : micro_seq_cond = INTERRUPT_REQ_I; //INTERRUPT_REQ[2:0], 6 unused
    endcase
  end
end

assign MICRO_SEQ_COND_O = micro_seq_cond ^ MICRO_SEQ_COND_INV_I;

//
////////////////////////////////////////

/////////////////////////////////////////////////////////////////////////////


/////////////////////////////////////////////////////////////////////////////
//                              ASSIGN OUTPUTS
/////////////////////////////////////////////////////////////////////////////

assign RA_CCR_RD_DATA_O[7] = e_reg;
assign RA_CCR_RD_DATA_O[6] = f_reg;
assign RA_CCR_RD_DATA_O[5] = h_reg;
assign RA_CCR_RD_DATA_O[4] = i_reg;
assign RA_CCR_RD_DATA_O[3] = n_reg;
assign RA_CCR_RD_DATA_O[2] = z_reg;
assign RA_CCR_RD_DATA_O[1] = v_reg;
assign RA_CCR_RD_DATA_O[0] = c_reg;

assign CCR_FLAGS_O[4] = h_reg;
assign CCR_FLAGS_O[3] = n_reg;
assign CCR_FLAGS_O[2] = z_reg;
assign CCR_FLAGS_O[1] = v_reg;
assign CCR_FLAGS_O[0] = c_reg;

assign CCR_F_NXT_O = f_nxt;
assign CCR_I_NXT_O = i_nxt;
assign NMI_MSK_NXT_O = nmi_msk_nxt;

/////////////////////////////////////////////////////////////////////////////

endmodule

