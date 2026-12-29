// [TURBO9_MICROCODE_HEADER_START]
//////////////////////////////////////////////////////////////////////////////
//                          Turbo9 Microprocessor IP
//////////////////////////////////////////////////////////////////////////////
// Website: www.turbo9.org
// Contact: team[at]turbo9[dot]org
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_MICROCODE_LICENSE_START]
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
// [TURBO9_MICROCODE_LICENSE_END]
//////////////////////////////////////////////////////////////////////////////
// Engineer: Kevin Phillipson & Michael Rywalt
// Description:
// Assembled from turbo9_urtl.asm file

//
//////////////////////////////////////////////////////////////////////////////
// History:
// 07.14.2023 - Kevin Phillipson
//   File header added
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_MICROCODE_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                                MODULE
/////////////////////////////////////////////////////////////////////////////
`include "turbo9_rtl_config.vh"

module turbo9_urtl_microcode
(
  // Inputs:
  input     [7:0] MICROCODE_ADR_I,

  // Control Vectors
  output reg [1:0] CV_MICRO_SEQ_OP_O,
  output reg [7:0] CV_MICRO_SEQ_BRANCH_ADDR_O,
  output reg [3:0] CV_DATA_ALU_A_SEL_O,
  output reg [2:0] CV_DATA_ALU_B_SEL_O,
  output reg [3:0] CV_DATA_ALU_WR_SEL_O,
  output reg [3:0] CV_ADDR_ALU_REG_SEL_O,
  output reg [2:0] CV_DATA_ALU_OP_O,
  output reg [2:0] CV_DATA_WIDTH_SEL_O,
  output reg [0:0] CV_DATA_ALU_SAU_EN_O,
  output reg [3:0] CV_CCR_OP_O,
  output reg [1:0] CV_DATA_ALU_COND_SEL_O,
  output reg [3:0] CV_MICRO_SEQ_COND_SEL_O,
  output reg [0:0] CV_MICRO_SEQ_COND_INV_O,
  output reg [1:0] CV_DMEM_OP_O,
  output reg [1:0] CV_STACK_OP_O 
);


/////////////////////////////////////////////////////////////////////////////
//                                  MICROCODE
/////////////////////////////////////////////////////////////////////////////

always @* begin
  //
  // Control Logic Defaults
  CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
  CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h0;  // INTERRUPT
  CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
  CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
  CV_DATA_ALU_WR_SEL_O = 4'hf;  // ZERO
  CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
  CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
  CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
  CV_DATA_ALU_SAU_EN_O = 1'h0;  // FALSE
  CV_CCR_OP_O = 4'h0;  // OP_OOOOOOOO
  CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
  CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
  CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
  CV_DMEM_OP_O = 2'h0;  // DMEM_OP_IDLE
  CV_STACK_OP_O = 2'h0;  // STACK_OP_IDLE
  //
  // Decode Microcode Address
  case (MICROCODE_ADR_I)

    // 0001: ; [TURBO9_HEADER_START]
    // 0002: ; ////////////////////////////////////////////////////////////////////////////
    // 0003: ;                          Turbo9 Microprocessor IP
    // 0004: ; ////////////////////////////////////////////////////////////////////////////
    // 0005: ; Website: www.turbo9.org
    // 0006: ; Contact: team[at]turbo9[dot]org
    // 0007: ; ////////////////////////////////////////////////////////////////////////////
    // 0008: ; [TURBO9_LICENSE_START]
    // 0009: ; BSD-1-Clause
    // 0010: ;
    // 0011: ; Copyright (c) 2020-2023
    // 0012: ; Kevin Phillipson
    // 0013: ; Michael Rywalt
    // 0014: ; All rights reserved.
    // 0015: ;
    // 0016: ; Redistribution and use in source and binary forms, with or without
    // 0017: ; modification, are permitted provided that the following conditions are met:
    // 0018: ;
    // 0019: ; 1. Redistributions of source code must retain the above copyright notice,
    // 0020: ;    this list of conditions and the following disclaimer.
    // 0021: ;
    // 0022: ; THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
    // 0023: ; AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
    // 0024: ; IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
    // 0025: ; ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDERS AND CONTRIBUTORS BE
    // 0026: ; LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
    // 0027: ; CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
    // 0028: ; SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
    // 0029: ; INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
    // 0030: ; CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
    // 0031: ; ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
    // 0032: ; POSSIBILITY OF SUCH DAMAGE.
    // 0033: ; [TURBO9_LICENSE_END]
    // 0034: ; ////////////////////////////////////////////////////////////////////////////
    // 0035: ; Engineer: Kevin Phillipson
    // 0036: ; Description: Turbo9 uRTL microcode
    // 0037: ;
    // 0038: ; vim syntax :set syn=urtl (link ./urtl.vim to ~/.vim/syntax/urtl.vim)
    // 0039: ;
    // 0040: ; ////////////////////////////////////////////////////////////////////////////
    // 0041: ; History:
    // 0042: ; 07.14.2023 - Kevin Phillipson
    // 0043: ;   File header added
    // 0044: ;
    // 0045: ; ////////////////////////////////////////////////////////////////////////////
    // 0046: ; [TURBO9_HEADER_END]
    // 0047: 
    // 0048: ; decode_init <tablename> <ctrl_vec> <default_string> <input width> ; Comment
    // 0049: 
    // 0050:   ; Jump Table A
    // 0051:   decode_init pg1_JTA cv_MICRO_SEQ_BRANCH_ADDR FF 8 ; Page 1
    // 0052:   decode_init pg2_JTA cv_MICRO_SEQ_BRANCH_ADDR FF 8 ; Page 2
    // 0053:   decode_init pg3_JTA cv_MICRO_SEQ_BRANCH_ADDR FF 8 ; Page 3
    // 0054:   
    // 0055:   ; Jump Table B
    // 0056:   decode_init pg1_JTB cv_MICRO_SEQ_BRANCH_ADDR FF 8 ; Page 1
    // 0057:   decode_init pg2_JTB cv_MICRO_SEQ_BRANCH_ADDR FF 8 ; Page 2
    // 0058:   decode_init pg3_JTB cv_MICRO_SEQ_BRANCH_ADDR FF 8 ; Page 3
    // 0059:   
    // 0060:   ; Register A Decode
    // 0061:   ; A side of ALU and ALU write
    // 0062:   decode_init pg1_R1  cv_R1_SEL x 8 ; Page 1 
    // 0063:   decode_init pg2_R1  cv_R1_SEL x 8 ; Page 2 
    // 0064:   decode_init pg3_R1  cv_R1_SEL x 8 ; Page 3 
    // 0065: 
    // 0066:   ; Register B Decode
    // 0067:   ; B side of ALU
    // 0068:   decode_init pg1_R2  cv_R2_SEL x 8 ; Page 1 
    // 0069:   decode_init pg2_R2  cv_R2_SEL x 8 ; Page 2 
    // 0070:   decode_init pg3_R2  cv_R2_SEL x 8 ; Page 3 
    // 0071: 
    // 0072:   ; Address Register Decode
    // 0073:   decode_init pg1_AR  cv_AR_SEL x 8 ; Page 1 
    // 0074:   decode_init pg2_AR  cv_AR_SEL x 8 ; Page 2 
    // 0075:   decode_init pg3_AR  cv_AR_SEL x 8 ; Page 3 
    // 0076: 
    // 0077: ; decode <tablename> <equ> <opcode0...opcodeN> ; Comment
    // 0078: ;
    // 0079: ; EXAMPLE:
    // 0080: ; decode pg1_JTA ABX $3A ; ABX(inh)
    // 0081: 
    // 0082:   ORG  $00
    // 0083: 
    // 0084: ; //////////////////////////////////////////// RESET / SWI / INTERRUPT
    // 0085: ; //
    // 0086: INTERRUPT:
    // 0087:   ; For RESET:
    // 0088:   ;   R1 is reset to PC
    // 0089:   ;   IDATA is reset to $FFFE
    // 0090: 
    // 0091:   decode pg1_JTA INTERRUPT        $3F ; SWI
    // 0092:   decode pg1_AR  S                $3F ; SWI
    // 0093:   decode pg1_R1  PC               $3F ; SWI
    // 0094:   decode pg1_JTB INTERRUPT_GO_VEC $3F ; SWI
    // 0095: 
    // 0096:   decode pg2_JTA INTERRUPT        $3F ; SWI2
    // 0097:   decode pg2_AR  S                $3F ; SWI2
    // 0098:   decode pg2_R1  PC               $3F ; SWI2
    // 0099:   decode pg2_JTB INTERRUPT_GO_VEC $3F ; SWI2
    // 0100: 
    // 0101:   decode pg3_JTA INTERRUPT        $3F ; SWI3
    // 0102:   decode pg3_AR  S                $3F ; SWI3
    // 0103:   decode pg3_R1  PC               $3F ; SWI3
    // 0104:   decode pg3_JTB INTERRUPT_GO_VEC $3F ; SWI3
    // 0105: 
    // 0106:   STACK_PUSH      ZERO  ; Prime the decode pipeline!
    // 0107: 
    // 0108:   CCR_OP_W        OP_Xooooooo ; Set E per INTERRUPT_FLAGS
    // 0109: 
    // 0110:   IF              STACK_DONE
    // 0111:   BRANCH          INTERRUPT_GO_VEC
    // 0112:   micro_op_end
    8'h00: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h4;  // INTERRUPT_GO_VEC
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_CCR_OP_O = 4'h6;  // OP_XOOOOOOO
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_STACK_OP_O = 2'h2;  // STACK_OP_PUSH
    end


    // 0113: 
    // 0114: INTERRUPT_LOOP:
    // 0115:   DATA_PASS_A     STACK_REG
    // 0116: 
    // 0117:   SET_DATA_WIDTH  W_STACK_REG
    // 0118: 
    // 0119:   STACK_PUSH      AR
    // 0120:   DMEM_STORE_W
    // 0121: 
    // 0122:   IF_NOT          STACK_DONE
    // 0123:   BRANCH          INTERRUPT_LOOP
    // 0124:   micro_op_end
    8'h01: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h1;  // INTERRUPT_LOOP
      CV_DATA_ALU_A_SEL_O = 4'h0;  // STACK_REG
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
      CV_STACK_OP_O = 2'h2;  // STACK_OP_PUSH
    end


    // 0125: 
    // 0126:   ; JTB is INTERRUPT_GO_VEC (SWI decode, hardware dispatch) or CWAI_WAIT
    // 0127:   JUMP_TABLE_B
    // 0128:   micro_op_end
    8'h02: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0129: 
    // 0130:   ; CWAI: state already stacked. The wait word that sees a request also
    // 0131:   ; reloads the vector and flags (uop_wait_interrupt_reg), then falls through
    // 0132: CWAI_WAIT:
    // 0133:   IF_NOT          INTERRUPT_REQ
    // 0134:   BRANCH          CWAI_WAIT
    // 0135:   micro_op_end
    8'h03: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h3;  // CWAI_WAIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h5;  // INTERRUPT_REQ
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0136: 
    // 0137:   ; R1 is PC
    // 0138: 
    // 0139: INTERRUPT_GO_VEC:
    // 0140:   SET_DATA_WIDTH  W_16
    // 0141: 
    // 0142:   ADDR_PASS       IDATA ; Interrupt vector
    // 0143:   DMEM_LOAD_W
    // 0144: 
    // 0145:   CCR_OP_W        OP_oXoXoooo ; Set I & F per INTERRUPT_FLAGS
    // 0146: 
    // 0147:   micro_op_end
    8'h04: begin
      CV_ADDR_ALU_REG_SEL_O = 4'he;  // IDATA
      CV_DATA_WIDTH_SEL_O = 3'h3;  // W_16
      CV_CCR_OP_O = 4'h7;  // OP_OXOXOOOO
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
    end


    // 0148: 
    // 0149:   ; Reads DMEM_RD directly, so R2 is free (CWAI uses it for CCR)
    // 0150:   DATA_PASS_B     DMEM_RD
    // 0151:   DATA_WRITE      R1 ; PC
    // 0152: 
    // 0153:   JUMP            GO_NEW_PC ; PC must be written before "JUMP_TABLE_A_NEXT_PC"
    // 0154:   micro_op_end
    8'h05: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h34;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0155: 
    // 0156: ; //////////////////////////////////////////// CWAI
    // 0157: ; //
    // 0158: CWAI:
    // 0159:   decode pg1_JTA CWAI      $3C ; CWAI (imm)
    // 0160:   decode pg1_JTB CWAI_WAIT $3C ; CWAI (imm)
    // 0161:   decode pg1_AR  S         $3C ; CWAI (imm)
    // 0162:   decode pg1_R1  PC        $3C ; CWAI (imm)
    // 0163:   decode pg1_R2  CCR       $3C ; CWAI (imm)
    // 0164: 
    // 0165:   DATA_AND        R2, IDATA ; CC AND #imm
    // 0166:   DATA_WRITE      R2
    // 0167: 
    // 0168:   SET_DATA_WIDTH  W_8
    // 0169: 
    // 0170:   CCR_OP_W        OP_XXXXXXXX
    // 0171: 
    // 0172:   JUMP            INTERRUPT ; E = 1, push all, then JTB = CWAI_WAIT
    // 0173:   micro_op_end
    8'h06: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h0;  // INTERRUPT
      CV_DATA_ALU_A_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_B_SEL_O = 3'h6;  // IDATA
      CV_DATA_ALU_WR_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_OP_O = 3'h4;  // A_AND_B
      CV_DATA_WIDTH_SEL_O = 3'h4;  // W_8
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0174: 
    // 0175: 
    // 0176: 
    // 0177: ; ////////////////////////////////////////////////////////////////////////////
    // 0178: ;                           LOAD ADDRESSING MODES
    // 0179: ; ////////////////////////////////////////////////////////////////////////////
    // 0180: ; //
    // 0181: LD_DIR_EXT:
    // 0182:   decode pg1_JTA LD_DIR_EXT $99 $B9 ; ADCA (dir ext)
    // 0183:   decode pg1_JTA LD_DIR_EXT $D9 $F9 ; ADCB (dir ext)
    // 0184:   ;                               
    // 0185:   decode pg1_JTA LD_DIR_EXT $9B $BB ; ADDA (dir ext)
    // 0186:   decode pg1_JTA LD_DIR_EXT $DB $FB ; ADDB (dir ext)
    // 0187:   decode pg1_JTA LD_DIR_EXT $D3 $F3 ; ADDD (dir ext)
    // 0188: ; //                              
    // 0189:   decode pg1_JTA LD_DIR_EXT $94 $B4 ; ANDA (dir ext)
    // 0190:   decode pg1_JTA LD_DIR_EXT $D4 $F4 ; ANDB (dir ext)
    // 0191: ; //                              
    // 0192:   decode pg1_JTA LD_DIR_EXT $08 $78 ; ASL LSL (dir ext)
    // 0193: ; //                              
    // 0194:   decode pg1_JTA LD_DIR_EXT $07 $77 ; ASR (dir ext)
    // 0195: ; //                              
    // 0196:   decode pg1_JTA LD_DIR_EXT $95 $B5 ; BITA (dir ext)
    // 0197:   decode pg1_JTA LD_DIR_EXT $D5 $F5 ; BITB (dir ext)
    // 0198: ; //                              
    // 0199:   decode pg1_JTA LD_DIR_EXT $91 $B1 ; CMPA (dir ext)
    // 0200:   decode pg1_JTA LD_DIR_EXT $D1 $F1 ; CMPB (dir ext)
    // 0201:   decode pg2_JTA LD_DIR_EXT $93 $B3 ; CMPD (dir ext)
    // 0202:   decode pg3_JTA LD_DIR_EXT $9C $BC ; CMPS (dir ext)
    // 0203:   decode pg3_JTA LD_DIR_EXT $93 $B3 ; CMPU (dir ext)
    // 0204:   decode pg1_JTA LD_DIR_EXT $9C $BC ; CMPX (dir ext)
    // 0205:   decode pg2_JTA LD_DIR_EXT $9C $BC ; CMPY (dir ext)
    // 0206: ; //                              
    // 0207:   decode pg1_JTA LD_DIR_EXT $03 $73 ; COM (dir ext)
    // 0208: ; //                              
    // 0209:   decode pg1_JTA LD_DIR_EXT $0A $7A ; DEC (dir ext)
    // 0210: ; //                              
    // 0211:   decode pg1_JTA LD_DIR_EXT $98 $B8 ; EORA (dir ext)
    // 0212:   decode pg1_JTA LD_DIR_EXT $D8 $F8 ; EORB (dir ext)
    // 0213: ; //                              
    // 0214:   decode pg1_JTA LD_DIR_EXT $0C $7C ; INC (dir ext)
    // 0215: ; //                              
    // 0216:   decode pg1_JTA LD_DIR_EXT $96 $B6 ; LDA (dir ext)
    // 0217:   decode pg1_JTA LD_DIR_EXT $D6 $F6 ; LDB (dir ext)
    // 0218:   decode pg1_JTA LD_DIR_EXT $DC $FC ; LDD (dir ext)
    // 0219:   decode pg2_JTA LD_DIR_EXT $DE $FE ; LDS (dir ext)
    // 0220:   decode pg1_JTA LD_DIR_EXT $DE $FE ; LDU (dir ext)
    // 0221:   decode pg1_JTA LD_DIR_EXT $9E $BE ; LDX (dir ext)
    // 0222:   decode pg2_JTA LD_DIR_EXT $9E $BE ; LDY (dir ext)
    // 0223: ; //                              
    // 0224:   decode pg1_JTA LD_DIR_EXT $04 $74 ; LSR (dir ext)
    // 0225: ; //                              
    // 0226:   decode pg1_JTA LD_DIR_EXT $00 $70 ; NEG (dir ext)
    // 0227: ; //                              
    // 0228:   decode pg1_JTA LD_DIR_EXT $9A $BA ; ORA (dir ext)
    // 0229:   decode pg1_JTA LD_DIR_EXT $DA $FA ; ORB (dir ext)
    // 0230: ; //                              
    // 0231:   decode pg1_JTA LD_DIR_EXT $09 $79 ; ROL (dir ext)
    // 0232:   decode pg1_JTA LD_DIR_EXT $06 $76 ; ROR (dir ext)
    // 0233: ; //                              
    // 0234:   decode pg1_JTA LD_DIR_EXT $92 $B2 ; SBCA (dir ext)
    // 0235:   decode pg1_JTA LD_DIR_EXT $D2 $F2 ; SBCB (dir ext)
    // 0236: ; //                              
    // 0237:   decode pg1_JTA LD_DIR_EXT $90 $B0 ; SUBA (dir ext)
    // 0238:   decode pg1_JTA LD_DIR_EXT $D0 $F0 ; SUBB (dir ext)
    // 0239:   decode pg1_JTA LD_DIR_EXT $93 $B3 ; SUBD (dir ext)
    // 0240: ; //                              
    // 0241:   decode pg1_JTA LD_DIR_EXT $0D $7D ; TST (dir ext)
    // 0242: 
    // 0243:   DATA_PASS_B     IDATA
    // 0244:   DATA_WRITE      EA
    // 0245: 
    // 0246:   SET_DATA_WIDTH  W_R1
    // 0247: 
    // 0248:   ADDR_PASS       IDATA
    // 0249:   DMEM_LOAD_W
    // 0250: 
    // 0251:   JUMP_TABLE_B
    // 0252:   micro_op_end
    8'h07: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h6;  // IDATA
      CV_DATA_ALU_WR_SEL_O = 4'hc;  // EA
      CV_ADDR_ALU_REG_SEL_O = 4'he;  // IDATA
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
    end


    // 0253: 
    // 0254: 
    // 0255: LD_INDEXED:
    // 0256:   decode pg1_JTA LD_INDEXED $A9 ; ADCA (idx)
    // 0257:   decode pg1_JTA LD_INDEXED $E9 ; ADCB (idx)
    // 0258: ; //                            
    // 0259:   decode pg1_JTA LD_INDEXED $AB ; ADDA (idx)
    // 0260:   decode pg1_JTA LD_INDEXED $EB ; ADDB (idx)
    // 0261:   decode pg1_JTA LD_INDEXED $E3 ; ADDD (idx)
    // 0262: ; //                            
    // 0263:   decode pg1_JTA LD_INDEXED $A4 ; ANDA (idx)
    // 0264:   decode pg1_JTA LD_INDEXED $E4 ; ANDB (idx)
    // 0265: ; //                            
    // 0266:   decode pg1_JTA LD_INDEXED $68 ; ASL LSL (idx)
    // 0267: ; //                            
    // 0268:   decode pg1_JTA LD_INDEXED $67 ; ASR (idx)
    // 0269: ; //                            
    // 0270:   decode pg1_JTA LD_INDEXED $A5 ; BITA (idx)
    // 0271:   decode pg1_JTA LD_INDEXED $E5 ; BITB (idx)
    // 0272: ; //                            
    // 0273:   decode pg1_JTA LD_INDEXED $A1 ; CMPA (idx)
    // 0274:   decode pg1_JTA LD_INDEXED $E1 ; CMPB (idx)
    // 0275:   decode pg2_JTA LD_INDEXED $A3 ; CMPD (idx)
    // 0276:   decode pg3_JTA LD_INDEXED $AC ; CMPS (idx)
    // 0277:   decode pg3_JTA LD_INDEXED $A3 ; CMPU (idx)
    // 0278:   decode pg1_JTA LD_INDEXED $AC ; CMPX (idx)
    // 0279:   decode pg2_JTA LD_INDEXED $AC ; CMPY (idx)
    // 0280: ; //                            
    // 0281:   decode pg1_JTA LD_INDEXED $63 ; COM (idx)
    // 0282: ; //                            
    // 0283:   decode pg1_JTA LD_INDEXED $6A ; DEC (idx)
    // 0284: ; //                            
    // 0285:   decode pg1_JTA LD_INDEXED $A8 ; EORA (idx)
    // 0286:   decode pg1_JTA LD_INDEXED $E8 ; EORB (idx)
    // 0287: ; //                            
    // 0288:   decode pg1_JTA LD_INDEXED $6C ; INC (idx)
    // 0289: ; //                            
    // 0290:   decode pg1_JTA LD_INDEXED $A6 ; LDA (idx)
    // 0291:   decode pg1_JTA LD_INDEXED $E6 ; LDB (idx)
    // 0292:   decode pg1_JTA LD_INDEXED $EC ; LDD (idx)
    // 0293:   decode pg2_JTA LD_INDEXED $EE ; LDS (idx)
    // 0294:   decode pg1_JTA LD_INDEXED $EE ; LDU (idx)
    // 0295:   decode pg1_JTA LD_INDEXED $AE ; LDX (idx)
    // 0296:   decode pg2_JTA LD_INDEXED $AE ; LDY (idx)
    // 0297: ; //                            
    // 0298:   decode pg1_JTA LD_INDEXED $64 ; LSR (idx)
    // 0299: ; //                            
    // 0300:   decode pg1_JTA LD_INDEXED $60 ; NEG (idx)
    // 0301: ; //                            
    // 0302:   decode pg1_JTA LD_INDEXED $AA ; ORA (idx)
    // 0303:   decode pg1_JTA LD_INDEXED $EA ; ORB (idx)
    // 0304: ; //                            
    // 0305:   decode pg1_JTA LD_INDEXED $69 ; ROL (idx)
    // 0306:   decode pg1_JTA LD_INDEXED $66 ; ROR (idx)
    // 0307: ; //                            
    // 0308:   decode pg1_JTA LD_INDEXED $A2 ; SBCA (idx)
    // 0309:   decode pg1_JTA LD_INDEXED $E2 ; SBCB (idx)
    // 0310: ; //                            
    // 0311:   decode pg1_JTA LD_INDEXED $A0 ; SUBA (idx)
    // 0312:   decode pg1_JTA LD_INDEXED $E0 ; SUBB (idx)
    // 0313:   decode pg1_JTA LD_INDEXED $A3 ; SUBD (idx)
    // 0314: ; //                            
    // 0315:   decode pg1_JTA LD_INDEXED $6D ; TST (idx)
    // 0316:   
    // 0317:   SET_DATA_WIDTH  W_R1_OR_IND
    // 0318: 
    // 0319:   ADDR_INX_OR_LOAD_IND ; JTA word only (postbyte read live)
    // 0320:   DMEM_LOAD_W ; LOAD_IND can override
    // 0321: 
    // 0322:   IF_NOT          INDIRECT
    // 0323:   BRANCH_TABLE_B
    // 0324:   micro_op_end
    8'h08: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_ADDR_ALU_REG_SEL_O = 4'h0;  // INDEXED
      CV_DATA_WIDTH_SEL_O = 3'h1;  // W_R1_OR_IND
      CV_MICRO_SEQ_COND_SEL_O = 4'h1;  // INDIRECT
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
    end


    // 0325: 
    // 0326: LD_INDIRECT:
    // 0327:   DATA_PASS_B     DMEM_RD
    // 0328:   DATA_WRITE      EA
    // 0329:   
    // 0330:   SET_DATA_WIDTH  W_R1
    // 0331: 
    // 0332:   ADDR_PASS       DMEM_RD
    // 0333:   DMEM_LOAD_W
    // 0334: 
    // 0335:   JUMP_TABLE_B
    // 0336:   micro_op_end
    8'h09: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'hc;  // EA
      CV_ADDR_ALU_REG_SEL_O = 4'hd;  // DMEM_RD
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
    end


    // 0337: ; //
    // 0338: ; ////////////////////////////////////////////////////////////////////////////
    // 0339: 
    // 0340: 
    // 0341: ; ////////////////////////////////////////////////////////////////////////////
    // 0342: ;                           STORE ADDRESSING MODES
    // 0343: ; ////////////////////////////////////////////////////////////////////////////
    // 0344: ; //
    // 0345: ST_INDEXED:
    // 0346:   decode pg1_JTA ST_INDEXED $6F ; CLR(idx)
    // 0347: ; //                                
    // 0348:   decode pg1_JTA ST_INDEXED $6E ; JMP(idx)
    // 0349: ; //                                
    // 0350:   decode pg1_JTA ST_INDEXED $AD ; JSR (idx)
    // 0351: ; //                                
    // 0352:   decode pg1_JTA ST_INDEXED $32 ; LEAS(inh)
    // 0353:   decode pg1_JTA ST_INDEXED $33 ; LEAU(inh)
    // 0354:   decode pg1_JTA ST_INDEXED $30 ; LEAX(inh)
    // 0355:   decode pg1_JTA ST_INDEXED $31 ; LEAY(inh)
    // 0356: ; //                                
    // 0357:   decode pg1_JTA ST_INDEXED $A7 ; STA (idx)
    // 0358:   decode pg1_JTA ST_INDEXED $E7 ; STB (idx)
    // 0359:   decode pg1_JTA ST_INDEXED $ED ; STD (idx)
    // 0360:   decode pg2_JTA ST_INDEXED $EF ; STS (idx)
    // 0361:   decode pg1_JTA ST_INDEXED $EF ; STU (idx)
    // 0362:   decode pg1_JTA ST_INDEXED $AF ; STX (idx)
    // 0363:   decode pg2_JTA ST_INDEXED $AF ; STY (idx)
    // 0364:   
    // 0365:   SET_DATA_WIDTH  W_R1_OR_IND
    // 0366: 
    // 0367:   ADDR_INX_OR_LOAD_IND ; JTA word only (postbyte read live)
    // 0368: 
    // 0369:   IF_NOT          INDIRECT
    // 0370:   BRANCH_TABLE_B
    // 0371:   micro_op_end
    8'h0a: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_ADDR_ALU_REG_SEL_O = 4'h0;  // INDEXED
      CV_DATA_WIDTH_SEL_O = 3'h1;  // W_R1_OR_IND
      CV_MICRO_SEQ_COND_SEL_O = 4'h1;  // INDIRECT
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0372: 
    // 0373: ST_INDIRECT:
    // 0374:   DATA_PASS_B     DMEM_RD
    // 0375:   DATA_WRITE      EA
    // 0376:   
    // 0377:   JUMP_TABLE_B
    // 0378:   micro_op_end
    8'h0b: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0379: 
    // 0380: ; //
    // 0381: ; ////////////////////////////////////////////////////////////////////////////
    // 0382: 
    // 0383: 
    // 0384: ; ////////////////////////////////////////////////////////////////////////////
    // 0385: ;                           INHERENT INSTRUCTIONS
    // 0386: ; ////////////////////////////////////////////////////////////////////////////
    // 0387: ; //
    // 0388: 
    // 0389: ; //////////////////////////////////////////// ABX
    // 0390: ; //
    // 0391: ABX:
    // 0392:   decode pg1_JTA ABX $3A ; ABX(inh)
    // 0393:   decode pg1_R1  X   $3A ; ABX(inh)
    // 0394:   decode pg1_R2  B   $3A ; ABX(inh)
    // 0395: 
    // 0396:   DATA_ADD        R1, R2
    // 0397:   DATA_WRITE      R1
    // 0398: 
    // 0399:   JUMP_TABLE_A_NEXT_PC
    // 0400:   micro_op_end
    8'h0c: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0401: 
    // 0402: ; //////////////////////////////////////////// EXG
    // 0403: ; //
    // 0404: EXG:
    // 0405:   decode pg1_JTA EXG $1E ; EXG(inh)
    // 0406: ; R1 = postbyte[7:0] $1E ; EXG(inh)
    // 0407: ; R2 = postbyte[3:0] $1E ; EXG(inh)
    // 0408: 
    // 0409:   DATA_PASS_A     R1
    // 0410:   DATA_WRITE      EA
    // 0411:   micro_op_end
    8'h0d: begin
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0412: 
    // 0413:   DATA_PASS_A     R2
    // 0414:   DATA_WRITE      R1
    // 0415:   
    // 0416:   CCR_OP_W        OP_XXXXXXXX ; Just in case CCR is destination
    // 0417:   micro_op_end
    8'h0e: begin
      CV_DATA_ALU_A_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0418: 
    // 0419:   DATA_PASS_A     EA
    // 0420:   DATA_WRITE      R2
    // 0421: 
    // 0422:   CCR_OP_W        OP_XXXXXXXX ; Just in case CCR is destination
    // 0423: 
    // 0424:   JUMP            GO_NEW_PC ; Just in case PC is destination
    // 0425:   micro_op_end
    8'h0f: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h34;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0426: 
    // 0427: 
    // 0428: ; //////////////////////////////////////////// LEA S or U
    // 0429: ; //
    // 0430: LEA_SU:
    // 0431:   decode pg1_JTB LEA_SU $32 ; LEAS(inh)
    // 0432:   decode pg1_R1  S      $32 ; LEAS(inh)
    // 0433:                             
    // 0434:   decode pg1_JTB LEA_SU $33 ; LEAU(inh)
    // 0435:   decode pg1_R1  U      $33 ; LEAU(inh)
    // 0436: 
    // 0437:   DATA_PASS_B     EA
    // 0438:   DATA_WRITE      R1
    // 0439: 
    // 0440:   JUMP_TABLE_A_NEXT_PC
    // 0441:   micro_op_end
    8'h10: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h4;  // EA
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0442: 
    // 0443: ; //////////////////////////////////////////// LEA X or Y
    // 0444: ; //
    // 0445: LEA_XY:
    // 0446:   decode pg1_JTB LEA_XY $30 ; LEAX(inh)
    // 0447:   decode pg1_R1  X      $30 ; LEAX(inh)
    // 0448:                             
    // 0449:   decode pg1_JTB LEA_XY $31 ; LEAY(inh)
    // 0450:   decode pg1_R1  Y      $31 ; LEAY(inh)
    // 0451: 
    // 0452:   DATA_PASS_B     EA
    // 0453:   DATA_WRITE      R1
    // 0454: 
    // 0455:   SET_DATA_WIDTH  W_R1
    // 0456: 
    // 0457:   CCR_OP_W        OP_oooooXoo 
    // 0458: 
    // 0459:   JUMP_TABLE_A_NEXT_PC
    // 0460:   micro_op_end
    8'h11: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h4;  // EA
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h1;  // OP_OOOOOXOO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0461: 
    // 0462: ; //////////////////////////////////////////// EMUL EMULS IDIV EDIV EDIVS IDIVS FDIV
    // 0463: ; //
    // 0464: SAU16:
    // 0465:   decode pg1_JTA SAU16 $14 ; EMUL (inh)
    // 0466:   decode pg1_R2  Y     $14 ; EMUL (inh)
    // 0467:   decode pg1_R1  D     $14 ; EMUL (inh)
    // 0468: 
    // 0469:   decode pg1_JTA SAU16 $15 ; EMULS (inh)
    // 0470:   decode pg1_R2  Y     $15 ; EMULS (inh)
    // 0471:   decode pg1_R1  D     $15 ; EMULS (inh)
    // 0472: 
    // 0473:   decode pg1_JTA SAU16 $18 ; IDIV (inh)
    // 0474:   decode pg1_R2  D     $18 ; IDIV (inh)
    // 0475:   decode pg1_R1  X     $18 ; IDIV (inh)
    // 0476: 
    // 0477:   decode pg2_JTA SAU16 $14 ; EDIV (inh)
    // 0478:   decode pg2_R2  D     $14 ; EDIV (inh)
    // 0479:   decode pg2_R1  Y     $14 ; EDIV (inh)
    // 0480:  
    // 0481:   decode pg2_JTA SAU16 $15 ; EDIVS (inh)
    // 0482:   decode pg2_R2  D     $15 ; EDIVS (inh)
    // 0483:   decode pg2_R1  Y     $15 ; EDIVS (inh)
    // 0484:   
    // 0485:   decode pg2_JTA SAU16 $19 ; FDIV (inh)
    // 0486:   decode pg2_R2  D     $19 ; FDIV (inh)
    // 0487:   decode pg2_R1  X     $19 ; FDIV (inh)
    // 0488: 
    // 0489:   decode pg2_JTA SAU16 $18 ; IDIVS (inh)
    // 0490:   decode pg2_R2  D     $18 ; IDIVS (inh)
    // 0491:   decode pg2_R1  X     $18 ; IDIVS (inh)
    // 0492: 
    // 0493:   DATA_SAU_EN
    // 0494: 
    // 0495:   IF_NOT          SAU_DONE
    // 0496:   BRANCH          SAU16
    // 0497:   micro_op_end
    8'h12: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h12;  // SAU16
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_MICRO_SEQ_COND_SEL_O = 4'h3;  // SAU_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0498: 
    // 0499: SAU16_DONE:
    // 0500: 
    // 0501:   DATA_SAU_DONE
    // 0502:   DATA_WRITE      R2
    // 0503: 
    // 0504:   JUMP            SAU8_DONE
    // 0505:   micro_op_end
    8'h13: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h15;  // SAU8_DONE
      CV_DATA_ALU_WR_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_OP_O = 3'h7;  // SAU
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0506: 
    // 0507: ; //////////////////////////////////////////// DAA MUL
    // 0508: ; //
    // 0509: SAU8:
    // 0510:   decode pg1_JTA SAU8 $19 ; DAA (inh)
    // 0511:   decode pg1_R1  D    $19 ; DAA (inh)
    // 0512: 
    // 0513:   decode pg1_JTA SAU8 $3D ; MUL (inh)
    // 0514:   decode pg1_R1  D    $3D ; MUL (inh)
    // 0515: 
    // 0516:   DATA_SAU_EN
    // 0517: 
    // 0518:   IF_NOT          SAU_DONE
    // 0519:   BRANCH          SAU8
    // 0520:   micro_op_end
    8'h14: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h14;  // SAU8
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_MICRO_SEQ_COND_SEL_O = 4'h3;  // SAU_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0521: 
    // 0522: SAU8_DONE:
    // 0523: 
    // 0524:   DATA_SAU_DONE
    // 0525:   DATA_WRITE      R1
    // 0526: 
    // 0527:   CCR_OP_W        OP_ooooXXXX ; SAU masks correct bits
    // 0528: 
    // 0529:   JUMP_TABLE_A_NEXT_PC
    // 0530:   micro_op_end
    8'h15: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h7;  // SAU
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
    end


    // 0531: 
    // 0532: ; //////////////////////////////////////////// SEX (in 1 micro-cycle!)
    // 0533: ; //
    // 0534: SEX:
    // 0535:   decode pg1_JTA SEX  $1D ; SEX(inh)
    // 0536:   decode pg1_R1  D    $1D ; SEX(inh)
    // 0537:   decode pg1_R2  SEXB $1D ; SEX(inh)
    // 0538: 
    // 0539:   DATA_PASS_B     R2
    // 0540:   DATA_WRITE      R1
    // 0541:   
    // 0542:   SET_DATA_WIDTH  W_R1
    // 0543: 
    // 0544:   CCR_OP_W        OP_ooooXXXo ; INFO Prog Man says V unaffected, datasheet says v=0
    // 0545: 
    // 0546:   JUMP_TABLE_A_NEXT_PC
    // 0547:   micro_op_end
    8'h16: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0548: 
    // 0549: ; //////////////////////////////////////////// CPY
    // 0550: ; //
    // 0551: CPY:
    // 0552:   decode pg2_JTA CPY $1F ; CPY (inh)
    // 0553: ; R1 = postbyte[7:0] $1F ; CPY (inh)
    // 0554: ; R2 = postbyte[3:0] $1F ; CPY (inh)
    // 0555: 
    // 0556: ; TODO INFO: could combine this state with SAU states
    // 0557: 
    // 0558:   DATA_SAU_EN ; initalize byte counter from D register
    // 0559:   micro_op_end
    8'h17: begin
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
    end


    // 0560:   
    // 0561: CPY_LOOP:
    // 0562:   DATA_SAU_EN ; enable byte counter
    // 0563: 
    // 0564:   SET_DATA_WIDTH  W_8
    // 0565: 
    // 0566:   ADDR_PASS       RR1_WR2
    // 0567:   DMEM_LOAD_W
    // 0568: 
    // 0569:   IF              SAU_DONE
    // 0570:   BRANCH          GO_NEW_PC
    // 0571:   micro_op_end
    8'h18: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h34;  // GO_NEW_PC
      CV_ADDR_ALU_REG_SEL_O = 4'h4;  // RR1_WR2
      CV_DATA_WIDTH_SEL_O = 3'h4;  // W_8
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_MICRO_SEQ_COND_SEL_O = 4'h3;  // SAU_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
    end


    // 0572:   
    // 0573:   DATA_SAU_EN ; enable byte counter
    // 0574: 
    // 0575:   SET_DATA_WIDTH  W_8
    // 0576: 
    // 0577:   DATA_PASS_B     DMEM_RD
    // 0578: 
    // 0579:   ADDR_PASS       RR1_WR2
    // 0580:   DMEM_STORE_W
    // 0581: 
    // 0582:   JUMP            CPY_LOOP
    // 0583:   micro_op_end
    8'h19: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h18;  // CPY_LOOP
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_ADDR_ALU_REG_SEL_O = 4'h4;  // RR1_WR2
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h4;  // W_8
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 0584: 
    // 0585: 
    // 0586: 
    // 0587: ; //////////////////////////////////////////// TFR
    // 0588: ; //
    // 0589: TFR:
    // 0590:   decode pg1_JTA TFR $1F ; TFR(inh)
    // 0591: ; R1 = postbyte[7:0] $1F ; TFR(inh)
    // 0592: ; R2 = postbyte[3:0] $1F ; TFR(inh)
    // 0593: 
    // 0594:   DATA_PASS_A     R1
    // 0595:   DATA_WRITE      R2
    // 0596: 
    // 0597:   CCR_OP_W        OP_XXXXXXXX ; Just in case CCR is destination
    // 0598: 
    // 0599:   JUMP            GO_NEW_PC ; Just in case PC is destination
    // 0600:   micro_op_end
    8'h1a: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h34;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0601: 
    // 0602: ; //
    // 0603: ; ////////////////////////////////////////////////////////////////////////////
    // 0604: 
    // 0605: 
    // 0606: ; ////////////////////////////////////////////////////////////////////////////
    // 0607: ;                        LOAD TYPE INSTRUCTIONS
    // 0608: ; ////////////////////////////////////////////////////////////////////////////
    // 0609: 
    // 0610: ; //////////////////////////////////////////// ADC
    // 0611: ; //
    // 0612: ADC:
    // 0613:   decode pg1_JTA ADC     $89         ; ADCA (imm)
    // 0614:   decode pg1_R1  A       $89         ; ADCA (imm)
    // 0615:   decode pg1_R2  IDATA   $89         ; ADCA (imm)
    // 0616:                                                    
    // 0617:   decode pg1_JTA ADC     $C9         ; ADCB (imm)
    // 0618:   decode pg1_R1  B       $C9         ; ADCB (imm)
    // 0619:   decode pg1_R2  IDATA   $C9         ; ADCB (imm)
    // 0620:                                          
    // 0621:   decode pg1_JTB ADC     $99 $A9 $B9 ; ADCA (dir idx ext)
    // 0622:   decode pg1_R1  A       $99 $A9 $B9 ; ADCA (dir idx ext)
    // 0623:   decode pg1_R2  DMEM_RD $99 $A9 $B9 ; ADCA (dir idx ext)
    // 0624:                                          
    // 0625:   decode pg1_JTB ADC     $D9 $E9 $F9 ; ADCB (dir idx ext)
    // 0626:   decode pg1_R1  B       $D9 $E9 $F9 ; ADCB (dir idx ext)
    // 0627:   decode pg1_R2  DMEM_RD $D9 $E9 $F9 ; ADCB (dir idx ext)
    // 0628: 
    // 0629:   DATA_ADDC       R1, R2
    // 0630:   DATA_WRITE      R1
    // 0631: 
    // 0632:   SET_DATA_WIDTH  W_R1
    // 0633: 
    // 0634:   CCR_OP_W        OP_ooXoXXXX ; H is masked for 16bit
    // 0635: 
    // 0636:   JUMP_TABLE_A_NEXT_PC
    // 0637:   micro_op_end
    8'h1b: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h4;  // OP_OOXOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h2;  // CARRY_BIT
    end


    // 0638: 
    // 0639: ; //////////////////////////////////////////// ADD
    // 0640: ; //
    // 0641: ADD:
    // 0642:   decode pg1_JTA ADD     $8B         ; ADDA (imm)
    // 0643:   decode pg1_R1  A       $8B         ; ADDA (imm)
    // 0644:   decode pg1_R2  IDATA   $8B         ; ADDA (imm)
    // 0645:                                                    
    // 0646:   decode pg1_JTA ADD     $CB         ; ADDB (imm)
    // 0647:   decode pg1_R1  B       $CB         ; ADDB (imm)
    // 0648:   decode pg1_R2  IDATA   $CB         ; ADDB (imm)
    // 0649:                                                    
    // 0650:   decode pg1_JTA ADD     $C3         ; ADDD (imm)
    // 0651:   decode pg1_R1  D       $C3         ; ADDD (imm)
    // 0652:   decode pg1_R2  IDATA   $C3         ; ADDD (imm)
    // 0653:                              
    // 0654:   decode pg1_JTB ADD     $9B $AB $BB ; ADDA (dir idx ext)
    // 0655:   decode pg1_R1  A       $9B $AB $BB ; ADDA (dir idx ext)
    // 0656:   decode pg1_R2  DMEM_RD $9B $AB $BB ; ADDA (dir idx ext)
    // 0657:                              
    // 0658:   decode pg1_JTB ADD     $DB $EB $FB ; ADDB (dir idx ext)
    // 0659:   decode pg1_R1  B       $DB $EB $FB ; ADDB (dir idx ext)
    // 0660:   decode pg1_R2  DMEM_RD $DB $EB $FB ; ADDB (dir idx ext)
    // 0661:                              
    // 0662:   decode pg1_JTB ADD     $D3 $E3 $F3 ; ADDD (dir idx ext)
    // 0663:   decode pg1_R1  D       $D3 $E3 $F3 ; ADDD (dir idx ext)
    // 0664:   decode pg1_R2  DMEM_RD $D3 $E3 $F3 ; ADDD (dir idx ext)
    // 0665: 
    // 0666:   DATA_ADD        R1, R2
    // 0667:   DATA_WRITE      R1
    // 0668: 
    // 0669:   SET_DATA_WIDTH  W_R1
    // 0670: 
    // 0671:   CCR_OP_W        OP_ooXoXXXX ; H is masked for 16bit
    // 0672: 
    // 0673:   JUMP_TABLE_A_NEXT_PC
    // 0674:   micro_op_end
    8'h1c: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h4;  // OP_OOXOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0675: 
    // 0676: 
    // 0677: ; //////////////////////////////////////////// AND
    // 0678: ; //
    // 0679: AND:
    // 0680:   decode pg1_JTA AND     $84         ; ANDA (imm)
    // 0681:   decode pg1_R1  A       $84         ; ANDA (imm)
    // 0682:   decode pg1_R2  IDATA   $84         ; ANDA (imm)
    // 0683:                                                    
    // 0684:   decode pg1_JTA AND     $C4         ; ANDB (imm)
    // 0685:   decode pg1_R1  B       $C4         ; ANDB (imm)
    // 0686:   decode pg1_R2  IDATA   $C4         ; ANDB (imm)
    // 0687:                                      
    // 0688:   decode pg1_JTB AND     $94 $A4 $B4 ; ANDA (dir idx ext)
    // 0689:   decode pg1_R1  A       $94 $A4 $B4 ; ANDA (dir idx ext)
    // 0690:   decode pg1_R2  DMEM_RD $94 $A4 $B4 ; ANDA (dir idx ext)
    // 0691:                                      
    // 0692:   decode pg1_JTB AND     $D4 $E4 $F4 ; ANDB (dir idx ext)
    // 0693:   decode pg1_R1  B       $D4 $E4 $F4 ; ANDB (dir idx ext)
    // 0694:   decode pg1_R2  DMEM_RD $D4 $E4 $F4 ; ANDB (dir idx ext)
    // 0695: 
    // 0696:   DATA_AND        R1, R2
    // 0697:   DATA_WRITE      R1
    // 0698: 
    // 0699:   SET_DATA_WIDTH  W_R1
    // 0700: 
    // 0701:   CCR_OP_W        OP_ooooXXXo 
    // 0702: 
    // 0703:   JUMP_TABLE_A_NEXT_PC
    // 0704:   micro_op_end
    8'h1d: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h4;  // A_AND_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0705: 
    // 0706: ANDCC:
    // 0707:   decode pg1_JTA ANDCC $1C ; ANDCC (imm)
    // 0708:   decode pg1_R1  CCR   $1C ; ANDCC (imm)
    // 0709:   decode pg1_R2  IDATA $1C ; ANDCC (imm)
    // 0710: 
    // 0711:   DATA_AND        R1, R2
    // 0712:   DATA_WRITE      R1
    // 0713: 
    // 0714:   SET_DATA_WIDTH  W_R1
    // 0715: 
    // 0716:   CCR_OP_W        OP_XXXXXXXX ; INFO: Never in a JTA micro-op!
    // 0717: 
    // 0718:   JUMP            GO_NEW_PC
    // 0719:   micro_op_end
    8'h1e: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h34;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h4;  // A_AND_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0720: 
    // 0721: ; //////////////////////////////////////////// BIT
    // 0722: ; //
    // 0723: BIT:
    // 0724:   decode pg1_JTA BIT     $85         ; BITA (imm)
    // 0725:   decode pg1_R1  A       $85         ; BITA (imm)
    // 0726:   decode pg1_R2  IDATA   $85         ; BITA (imm)
    // 0727:                                                 
    // 0728:   decode pg1_JTA BIT     $C5         ; BITB (imm)
    // 0729:   decode pg1_R1  B       $C5         ; BITB (imm)
    // 0730:   decode pg1_R2  IDATA   $C5         ; BITB (imm)
    // 0731:                              
    // 0732:   decode pg1_JTB BIT     $95 $A5 $B5 ; BITA (dir idx ext)
    // 0733:   decode pg1_R1  A       $95 $A5 $B5 ; BITA (dir idx ext)
    // 0734:   decode pg1_R2  DMEM_RD $95 $A5 $B5 ; BITA (dir idx ext)
    // 0735:                              
    // 0736:   decode pg1_JTB BIT     $D5 $E5 $F5 ; BITB (dir idx ext)
    // 0737:   decode pg1_R1  B       $D5 $E5 $F5 ; BITB (dir idx ext)
    // 0738:   decode pg1_R2  DMEM_RD $D5 $E5 $F5 ; BITB (dir idx ext)
    // 0739: 
    // 0740:   DATA_AND        R1, R2
    // 0741: 
    // 0742:   SET_DATA_WIDTH  W_R1
    // 0743: 
    // 0744:   CCR_OP_W        OP_ooooXXXo 
    // 0745: 
    // 0746:   JUMP_TABLE_A_NEXT_PC
    // 0747:   micro_op_end
    8'h1f: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_OP_O = 3'h4;  // A_AND_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0748: 
    // 0749: ; //////////////////////////////////////////// CMP
    // 0750: ; //
    // 0751: CMP:
    // 0752:   decode pg1_JTA CMP     $81         ; CMPA (imm)
    // 0753:   decode pg1_R1  A       $81         ; CMPA (imm)
    // 0754:   decode pg1_R2  IDATA   $81         ; CMPA (imm)
    // 0755:                                                
    // 0756:   decode pg1_JTA CMP     $C1         ; CMPB (imm)
    // 0757:   decode pg1_R1  B       $C1         ; CMPB (imm)
    // 0758:   decode pg1_R2  IDATA   $C1         ; CMPB (imm)
    // 0759:                                                
    // 0760:   decode pg2_JTA CMP     $83         ; CMPD (imm)
    // 0761:   decode pg2_R1  D       $83         ; CMPD (imm)
    // 0762:   decode pg2_R2  IDATA   $83         ; CMPD (imm)
    // 0763:                                                
    // 0764:   decode pg3_JTA CMP     $8C         ; CMPS (imm)
    // 0765:   decode pg3_R1  S       $8C         ; CMPS (imm)
    // 0766:   decode pg3_R2  IDATA   $8C         ; CMPS (imm)
    // 0767:                                                
    // 0768:   decode pg3_JTA CMP     $83         ; CMPU (imm)
    // 0769:   decode pg3_R1  U       $83         ; CMPU (imm)
    // 0770:   decode pg3_R2  IDATA   $83         ; CMPU (imm)
    // 0771:                                                
    // 0772:   decode pg1_JTA CMP     $8C         ; CMPX (imm)
    // 0773:   decode pg1_R1  X       $8C         ; CMPX (imm)
    // 0774:   decode pg1_R2  IDATA   $8C         ; CMPX (imm)
    // 0775:                                                
    // 0776:   decode pg2_JTA CMP     $8C         ; CMPY (imm)
    // 0777:   decode pg2_R1  Y       $8C         ; CMPY (imm)
    // 0778:   decode pg2_R2  IDATA   $8C         ; CMPY (imm)
    // 0779:                              
    // 0780:   decode pg1_JTB CMP     $91 $A1 $B1 ; CMPA (dir idx ext)
    // 0781:   decode pg1_R1  A       $91 $A1 $B1 ; CMPA (dir idx ext)
    // 0782:   decode pg1_R2  DMEM_RD $91 $A1 $B1 ; CMPA (dir idx ext)
    // 0783:                              
    // 0784:   decode pg1_JTB CMP     $D1 $E1 $F1 ; CMPB (dir idx ext)
    // 0785:   decode pg1_R1  B       $D1 $E1 $F1 ; CMPB (dir idx ext)
    // 0786:   decode pg1_R2  DMEM_RD $D1 $E1 $F1 ; CMPB (dir idx ext)
    // 0787:                              
    // 0788:   decode pg2_JTB CMP     $93 $A3 $B3 ; CMPD (dir idx ext)
    // 0789:   decode pg2_R1  D       $93 $A3 $B3 ; CMPD (dir idx ext)
    // 0790:   decode pg2_R2  DMEM_RD $93 $A3 $B3 ; CMPD (dir idx ext)
    // 0791:                              
    // 0792:   decode pg3_JTB CMP     $9C $AC $BC ; CMPS (dir idx ext)
    // 0793:   decode pg3_R1  S       $9C $AC $BC ; CMPS (dir idx ext)
    // 0794:   decode pg3_R2  DMEM_RD $9C $AC $BC ; CMPS (dir idx ext)
    // 0795:                              
    // 0796:   decode pg3_JTB CMP     $93 $A3 $B3 ; CMPU (dir idx ext)
    // 0797:   decode pg3_R1  U       $93 $A3 $B3 ; CMPU (dir idx ext)
    // 0798:   decode pg3_R2  DMEM_RD $93 $A3 $B3 ; CMPU (dir idx ext)
    // 0799:                              
    // 0800:   decode pg1_JTB CMP     $9C $AC $BC ; CMPX (dir idx ext)
    // 0801:   decode pg1_R1  X       $9C $AC $BC ; CMPX (dir idx ext)
    // 0802:   decode pg1_R2  DMEM_RD $9C $AC $BC ; CMPX (dir idx ext)
    // 0803:                              
    // 0804:   decode pg2_JTB CMP     $9C $AC $BC ; CMPY (dir idx ext)
    // 0805:   decode pg2_R1  Y       $9C $AC $BC ; CMPY (dir idx ext)
    // 0806:   decode pg2_R2  DMEM_RD $9C $AC $BC ; CMPY (dir idx ext)
    // 0807: 
    // 0808:   DATA_SUB        R1, R2
    // 0809: 
    // 0810:   SET_DATA_WIDTH  W_R1
    // 0811: 
    // 0812:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 0813: 
    // 0814:   JUMP_TABLE_A_NEXT_PC
    // 0815:   micro_op_end
    8'h20: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0816: 
    // 0817: ; //////////////////////////////////////////// EOR
    // 0818: ; //
    // 0819: EOR:
    // 0820:   decode pg1_JTA EOR     $88         ; EORA (imm)
    // 0821:   decode pg1_R1  A       $88         ; EORA (imm)
    // 0822:   decode pg1_R2  IDATA   $88         ; EORA (imm)
    // 0823:                                                 
    // 0824:   decode pg1_JTA EOR     $C8         ; EORB (imm)
    // 0825:   decode pg1_R1  B       $C8         ; EORB (imm)
    // 0826:   decode pg1_R2  IDATA   $C8         ; EORB (imm)
    // 0827:                              
    // 0828:   decode pg1_JTB EOR     $98 $A8 $B8 ; EORA (dir idx ext)
    // 0829:   decode pg1_R1  A       $98 $A8 $B8 ; EORA (dir idx ext)
    // 0830:   decode pg1_R2  DMEM_RD $98 $A8 $B8 ; EORA (dir idx ext)
    // 0831:                              
    // 0832:   decode pg1_JTB EOR     $D8 $E8 $F8 ; EORB (dir idx ext)
    // 0833:   decode pg1_R1  B       $D8 $E8 $F8 ; EORB (dir idx ext)
    // 0834:   decode pg1_R2  DMEM_RD $D8 $E8 $F8 ; EORB (dir idx ext)
    // 0835: 
    // 0836:   DATA_XOR        R1, R2
    // 0837:   DATA_WRITE      R1
    // 0838: 
    // 0839:   SET_DATA_WIDTH  W_R1
    // 0840: 
    // 0841:   CCR_OP_W        OP_ooooXXXo 
    // 0842: 
    // 0843:   JUMP_TABLE_A_NEXT_PC
    // 0844:   micro_op_end
    8'h21: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h6;  // A_XOR_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0845: 
    // 0846: ; //////////////////////////////////////////// LD
    // 0847: ; //
    // 0848: LD:
    // 0849:   decode pg1_JTA LD      $86         ; LDA (imm)
    // 0850:   decode pg1_R1  A       $86         ; LDA (imm)
    // 0851:   decode pg1_R2  IDATA   $86         ; LDA (imm)
    // 0852:                                                 
    // 0853:   decode pg1_JTA LD      $C6         ; LDB (imm)
    // 0854:   decode pg1_R1  B       $C6         ; LDB (imm)
    // 0855:   decode pg1_R2  IDATA   $C6         ; LDB (imm)
    // 0856:                                                 
    // 0857:   decode pg1_JTA LD      $CC         ; LDD (imm)
    // 0858:   decode pg1_R1  D       $CC         ; LDD (imm)
    // 0859:   decode pg1_R2  IDATA   $CC         ; LDD (imm)
    // 0860:                                                 
    // 0861:   decode pg2_JTA LD      $CE         ; LDS (imm)
    // 0862:   decode pg2_R1  S       $CE         ; LDS (imm)
    // 0863:   decode pg2_R2  IDATA   $CE         ; LDS (imm)
    // 0864:                                                 
    // 0865:   decode pg1_JTA LD      $CE         ; LDU (imm)
    // 0866:   decode pg1_R1  U       $CE         ; LDU (imm)
    // 0867:   decode pg1_R2  IDATA   $CE         ; LDU (imm)
    // 0868:                                                 
    // 0869:   decode pg1_JTA LD      $8E         ; LDX (imm)
    // 0870:   decode pg1_R1  X       $8E         ; LDX (imm)
    // 0871:   decode pg1_R2  IDATA   $8E         ; LDX (imm)
    // 0872:                                                 
    // 0873:   decode pg2_JTA LD      $8E         ; LDY (imm)
    // 0874:   decode pg2_R1  Y       $8E         ; LDY (imm)
    // 0875:   decode pg2_R2  IDATA   $8E         ; LDY (imm)
    // 0876:                              
    // 0877:   decode pg1_JTB LD      $96 $A6 $B6 ; LDA (dir idx ext)
    // 0878:   decode pg1_R1  A       $96 $A6 $B6 ; LDA (dir idx ext)
    // 0879:   decode pg1_R2  DMEM_RD $96 $A6 $B6 ; LDA (dir idx ext)
    // 0880:                              
    // 0881:   decode pg1_JTB LD      $D6 $E6 $F6 ; LDB (dir idx ext)
    // 0882:   decode pg1_R1  B       $D6 $E6 $F6 ; LDB (dir idx ext)
    // 0883:   decode pg1_R2  DMEM_RD $D6 $E6 $F6 ; LDB (dir idx ext)
    // 0884:                              
    // 0885:   decode pg1_JTB LD      $DC $EC $FC ; LDD (dir idx ext)
    // 0886:   decode pg1_R1  D       $DC $EC $FC ; LDD (dir idx ext)
    // 0887:   decode pg1_R2  DMEM_RD $DC $EC $FC ; LDD (dir idx ext)
    // 0888:                              
    // 0889:   decode pg2_JTB LD      $DE $EE $FE ; LDS (dir idx ext)
    // 0890:   decode pg2_R1  S       $DE $EE $FE ; LDS (dir idx ext)
    // 0891:   decode pg2_R2  DMEM_RD $DE $EE $FE ; LDS (dir idx ext)
    // 0892:                              
    // 0893:   decode pg1_JTB LD      $DE $EE $FE ; LDU (dir idx ext)
    // 0894:   decode pg1_R1  U       $DE $EE $FE ; LDU (dir idx ext)
    // 0895:   decode pg1_R2  DMEM_RD $DE $EE $FE ; LDU (dir idx ext)
    // 0896:                              
    // 0897:   decode pg1_JTB LD      $9E $AE $BE ; LDX (dir idx ext)
    // 0898:   decode pg1_R1  X       $9E $AE $BE ; LDX (dir idx ext)
    // 0899:   decode pg1_R2  DMEM_RD $9E $AE $BE ; LDX (dir idx ext)
    // 0900:                              
    // 0901:   decode pg2_JTB LD      $9E $AE $BE ; LDY (dir idx ext)
    // 0902:   decode pg2_R1  Y       $9E $AE $BE ; LDY (dir idx ext)
    // 0903:   decode pg2_R2  DMEM_RD $9E $AE $BE ; LDY (dir idx ext)
    // 0904: 
    // 0905:   DATA_PASS_B     R2
    // 0906:   DATA_WRITE      R1
    // 0907: 
    // 0908:   SET_DATA_WIDTH  W_R1
    // 0909: 
    // 0910:   CCR_OP_W        OP_ooooXXXo
    // 0911: 
    // 0912:   JUMP_TABLE_A_NEXT_PC
    // 0913:   micro_op_end
    8'h22: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0914: 
    // 0915: ; //////////////////////////////////////////// OR
    // 0916: ; //
    // 0917: OR:
    // 0918:   decode pg1_JTA OR      $8A         ; ORA (imm)
    // 0919:   decode pg1_R1  A       $8A         ; ORA (imm)
    // 0920:   decode pg1_R2  IDATA   $8A         ; ORA (imm)
    // 0921:                                                 
    // 0922:   decode pg1_JTA OR      $CA         ; ORB (imm)
    // 0923:   decode pg1_R1  B       $CA         ; ORB (imm)
    // 0924:   decode pg1_R2  IDATA   $CA         ; ORB (imm)
    // 0925:                              
    // 0926:   decode pg1_JTB OR      $9A $AA $BA ; ORA (dir idx ext)
    // 0927:   decode pg1_R1  A       $9A $AA $BA ; ORA (dir idx ext)
    // 0928:   decode pg1_R2  DMEM_RD $9A $AA $BA ; ORA (dir idx ext)
    // 0929:                              
    // 0930:   decode pg1_JTB OR      $DA $EA $FA ; ORB (dir idx ext)
    // 0931:   decode pg1_R1  B       $DA $EA $FA ; ORB (dir idx ext)
    // 0932:   decode pg1_R2  DMEM_RD $DA $EA $FA ; ORB (dir idx ext)
    // 0933: 
    // 0934:   DATA_OR         R1, R2
    // 0935:   DATA_WRITE      R1
    // 0936: 
    // 0937:   SET_DATA_WIDTH  W_R1
    // 0938: 
    // 0939:   CCR_OP_W        OP_ooooXXXo 
    // 0940: 
    // 0941:   JUMP_TABLE_A_NEXT_PC
    // 0942:   micro_op_end
    8'h23: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h5;  // A_OR_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0943: 
    // 0944: ORCC:
    // 0945:   decode pg1_JTA ORCC  $1A ; ORCC (imm)
    // 0946:   decode pg1_R1  CCR   $1A ; ORCC (imm)
    // 0947:   decode pg1_R2  IDATA $1A ; ORCC (imm)
    // 0948: 
    // 0949:   DATA_OR         R1, R2   
    // 0950:   DATA_WRITE      R1
    // 0951: 
    // 0952:   SET_DATA_WIDTH  W_R1
    // 0953: 
    // 0954:   CCR_OP_W        OP_XXXXXXXX ; INFO: Never in a JTA micro-op!
    // 0955: 
    // 0956:   JUMP            GO_NEW_PC
    // 0957:   micro_op_end
    8'h24: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h34;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h5;  // A_OR_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0958: 
    // 0959: ; //////////////////////////////////////////// SBC
    // 0960: ; //
    // 0961: SBC:
    // 0962:   decode pg1_JTA SBC     $82         ; SBCA (imm)
    // 0963:   decode pg1_R1  A       $82         ; SBCA (imm)
    // 0964:   decode pg1_R2  IDATA   $82         ; SBCA (imm)
    // 0965:                                                 
    // 0966:   decode pg1_JTA SBC     $C2         ; SBCB (imm)
    // 0967:   decode pg1_R1  B       $C2         ; SBCB (imm)
    // 0968:   decode pg1_R2  IDATA   $C2         ; SBCB (imm)
    // 0969:                              
    // 0970:   decode pg1_JTB SBC     $92 $A2 $B2 ; SBCA (dir idx ext)
    // 0971:   decode pg1_R1  A       $92 $A2 $B2 ; SBCA (dir idx ext)
    // 0972:   decode pg1_R2  DMEM_RD $92 $A2 $B2 ; SBCA (dir idx ext)
    // 0973:                                                      
    // 0974:   decode pg1_JTB SBC     $D2 $E2 $F2 ; SBCB (dir idx ext)
    // 0975:   decode pg1_R1  B       $D2 $E2 $F2 ; SBCB (dir idx ext)
    // 0976:   decode pg1_R2  DMEM_RD $D2 $E2 $F2 ; SBCB (dir idx ext)
    // 0977: 
    // 0978:   DATA_SUBC       R1, R2
    // 0979:   DATA_WRITE      R1
    // 0980: 
    // 0981:   SET_DATA_WIDTH  W_R1
    // 0982: 
    // 0983:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 0984: 
    // 0985:   JUMP_TABLE_A_NEXT_PC
    // 0986:   micro_op_end
    8'h25: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h2;  // CARRY_BIT
    end


    // 0987: 
    // 0988: ; //////////////////////////////////////////// SUB
    // 0989: ; //
    // 0990: SUB:
    // 0991:   decode pg1_JTA SUB     $80         ; SUBA (imm)
    // 0992:   decode pg1_R1  A       $80         ; SUBA (imm)
    // 0993:   decode pg1_R2  IDATA   $80         ; SUBA (imm)
    // 0994:                                                 
    // 0995:   decode pg1_JTA SUB     $C0         ; SUBB (imm)
    // 0996:   decode pg1_R1  B       $C0         ; SUBB (imm)
    // 0997:   decode pg1_R2  IDATA   $C0         ; SUBB (imm)
    // 0998:                                                 
    // 0999:   decode pg1_JTA SUB     $83         ; SUBD (imm)
    // 1000:   decode pg1_R1  D       $83         ; SUBD (imm)
    // 1001:   decode pg1_R2  IDATA   $83         ; SUBD (imm)
    // 1002:                              
    // 1003:   decode pg1_JTB SUB     $90 $A0 $B0 ; SUBA (dir idx ext)
    // 1004:   decode pg1_R1  A       $90 $A0 $B0 ; SUBA (dir idx ext)
    // 1005:   decode pg1_R2  DMEM_RD $90 $A0 $B0 ; SUBA (dir idx ext)
    // 1006:                                                       
    // 1007:   decode pg1_JTB SUB     $D0 $E0 $F0 ; SUBB (dir idx ext)
    // 1008:   decode pg1_R1  B       $D0 $E0 $F0 ; SUBB (dir idx ext)
    // 1009:   decode pg1_R2  DMEM_RD $D0 $E0 $F0 ; SUBB (dir idx ext)
    // 1010:                                                       
    // 1011:   decode pg1_JTB SUB     $93 $A3 $B3 ; SUBD (dir idx ext)
    // 1012:   decode pg1_R1  D       $93 $A3 $B3 ; SUBD (dir idx ext)
    // 1013:   decode pg1_R2  DMEM_RD $93 $A3 $B3 ; SUBD (dir idx ext)
    // 1014: 
    // 1015:   DATA_SUB        R1, R2
    // 1016:   DATA_WRITE      R1
    // 1017: 
    // 1018:   SET_DATA_WIDTH  W_R1
    // 1019: 
    // 1020:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected (8-bit)
    // 1021: 
    // 1022:   JUMP_TABLE_A_NEXT_PC
    // 1023:   micro_op_end
    8'h26: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 1024: 
    // 1025: 
    // 1026: ; //
    // 1027: ; ////////////////////////////////////////////////////////////////////////////
    // 1028: 
    // 1029: 
    // 1030: ; ////////////////////////////////////////////////////////////////////////////
    // 1031: ;                        STORE INSTRUCTIONS
    // 1032: ; ////////////////////////////////////////////////////////////////////////////
    // 1033: ; //
    // 1034: 
    // 1035: ; //////////////////////////////////////////// ST
    // 1036: ; //
    // 1037: ST:
    // 1038:   decode pg1_JTA ST    $97 $B7 ; STA (dir ext)
    // 1039:   decode pg1_R1  A     $97 $B7 ; STA (dir ext)
    // 1040:   decode pg1_AR  IDATA $97 $B7 ; STA (dir ext)
    // 1041:                            
    // 1042:   decode pg1_JTA ST    $D7 $F7 ; STB (dir ext)
    // 1043:   decode pg1_R1  B     $D7 $F7 ; STB (dir ext)
    // 1044:   decode pg1_AR  IDATA $D7 $F7 ; STB (dir ext)
    // 1045:                            
    // 1046:   decode pg1_JTA ST    $DD $FD ; STD (dir ext)
    // 1047:   decode pg1_R1  D     $DD $FD ; STD (dir ext)
    // 1048:   decode pg1_AR  IDATA $DD $FD ; STD (dir ext)
    // 1049:                            
    // 1050:   decode pg2_JTA ST    $DF $FF ; STS (dir ext)
    // 1051:   decode pg2_R1  S     $DF $FF ; STS (dir ext)
    // 1052:   decode pg2_AR  IDATA $DF $FF ; STS (dir ext)
    // 1053:                            
    // 1054:   decode pg1_JTA ST    $DF $FF ; STU (dir ext)
    // 1055:   decode pg1_R1  U     $DF $FF ; STU (dir ext)
    // 1056:   decode pg1_AR  IDATA $DF $FF ; STU (dir ext)
    // 1057:                            
    // 1058:   decode pg1_JTA ST    $9F $BF ; STX (dir ext)
    // 1059:   decode pg1_R1  X     $9F $BF ; STX (dir ext)
    // 1060:   decode pg1_AR  IDATA $9F $BF ; STX (dir ext)
    // 1061:                            
    // 1062:   decode pg2_JTA ST    $9F $BF ; STY (dir ext)
    // 1063:   decode pg2_R1  Y     $9F $BF ; STY (dir ext)
    // 1064:   decode pg2_AR  IDATA $9F $BF ; STY (dir ext)
    // 1065:                            
    // 1066:   decode pg1_JTB ST    $A7     ; STA (idx)
    // 1067:   decode pg1_R1  A     $A7     ; STA (idx)
    // 1068:   decode pg1_AR  EA    $A7     ; STA (idx)
    // 1069:                                    
    // 1070:   decode pg1_JTB ST    $E7     ; STB (idx)
    // 1071:   decode pg1_R1  B     $E7     ; STB (idx)
    // 1072:   decode pg1_AR  EA    $E7     ; STB (idx)
    // 1073:                                    
    // 1074:   decode pg1_JTB ST    $ED     ; STD (idx)
    // 1075:   decode pg1_R1  D     $ED     ; STD (idx)
    // 1076:   decode pg1_AR  EA    $ED     ; STD (idx)
    // 1077:                                    
    // 1078:   decode pg2_JTB ST    $EF     ; STS (idx)
    // 1079:   decode pg2_R1  S     $EF     ; STS (idx)
    // 1080:   decode pg2_AR  EA    $EF     ; STS (idx)
    // 1081:                                    
    // 1082:   decode pg1_JTB ST    $EF     ; STU (idx)
    // 1083:   decode pg1_R1  U     $EF     ; STU (idx)
    // 1084:   decode pg1_AR  EA    $EF     ; STU (idx)
    // 1085:                                    
    // 1086:   decode pg1_JTB ST    $AF     ; STX (idx)
    // 1087:   decode pg1_R1  X     $AF     ; STX (idx)
    // 1088:   decode pg1_AR  EA    $AF     ; STX (idx)
    // 1089:                                    
    // 1090:   decode pg2_JTB ST    $AF     ; STY (idx)
    // 1091:   decode pg2_R1  Y     $AF     ; STY (idx)
    // 1092:   decode pg2_AR  EA    $AF     ; STY (idx)
    // 1093: 
    // 1094:   DATA_PASS_A     R1
    // 1095: 
    // 1096:   SET_DATA_WIDTH  W_R1
    // 1097: 
    // 1098:   CCR_OP_W        OP_ooooXXXo
    // 1099: 
    // 1100:   ADDR_PASS       AR
    // 1101:   DMEM_STORE_W
    // 1102: 
    // 1103:   JUMP_TABLE_A_NEXT_PC
    // 1104:   micro_op_end
    8'h27: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 1105: 
    // 1106: ; //
    // 1107: ; ////////////////////////////////////////////////////////////////////////////
    // 1108: 
    // 1109: 
    // 1110: ; ////////////////////////////////////////////////////////////////////////////
    // 1111: ;                   MODIFY MEMORY OR ACCUMULATOR INSTRUCTIONS
    // 1112: ; ////////////////////////////////////////////////////////////////////////////
    // 1113: ; //
    // 1114: 
    // 1115: ; //////////////////////////////////////////// ASL LSL
    // 1116: ; //
    // 1117: ASL_LSL:
    // 1118:   decode pg1_JTA ASL_LSL $48         ; ASLA LSLA (inh)
    // 1119:   decode pg1_R1  A       $48         ; ASLA LSLA (inh)
    // 1120:                                         
    // 1121:   decode pg1_JTA ASL_LSL $58         ; ASLB LSLB (inh)
    // 1122:   decode pg1_R1  B       $58         ; ASLB LSLB (inh)
    // 1123:                              
    // 1124:   decode pg1_JTB ASL_LSL $08 $68 $78 ; ASL LSL (dir idx ext)
    // 1125:   decode pg1_R1  DMEM_RD $08 $68 $78 ; ASL LSL (dir idx ext)
    // 1126: 
    // 1127:   DATA_LSHIFT_W   R1, ZERO_BIT
    // 1128:   DATA_WRITE      R1
    // 1129: 
    // 1130:   SET_DATA_WIDTH  W_R1
    // 1131: 
    // 1132:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 1133: 
    // 1134:   ADDR_PASS       EA
    // 1135:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1136: 
    // 1137:   JUMP_TABLE_A_NEXT_PC
    // 1138:   micro_op_end
    8'h28: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_ADDR_ALU_REG_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h2;  // LSHIFT_A
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 1139: 
    // 1140: ; //////////////////////////////////////////// ASR
    // 1141: ; //
    // 1142: ASR:
    // 1143:   decode pg1_JTA ASR     $47         ; ASRA (inh)
    // 1144:   decode pg1_R1  A       $47         ; ASRA (inh)
    // 1145:                                          
    // 1146:   decode pg1_JTA ASR     $57         ; ASRB (inh)
    // 1147:   decode pg1_R1  B       $57         ; ASRB (inh)
    // 1148:                              
    // 1149:   decode pg1_JTB ASR     $07 $67 $77 ; ASR (dir idx ext)
    // 1150:   decode pg1_R1  DMEM_RD $07 $67 $77 ; ASR (dir idx ext)
    // 1151: 
    // 1152:   DATA_RSHIFT_W   SIGN_BIT, R1
    // 1153:   DATA_WRITE      R1
    // 1154: 
    // 1155:   SET_DATA_WIDTH  W_R1
    // 1156: 
    // 1157:   CCR_OP_W        OP_ooooXXoX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 1158: 
    // 1159:   ADDR_PASS       EA
    // 1160:   DMEM_STORE_W  ; Disabled for inherent addressing modes
    // 1161: 
    // 1162:   JUMP_TABLE_A_NEXT_PC
    // 1163:   micro_op_end
    8'h29: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_ADDR_ALU_REG_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h3;  // RSHIFT_A
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h5;  // OP_OOOOXXOX
      CV_DATA_ALU_COND_SEL_O = 2'h3;  // SIGN_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 1164: 
    // 1165: ; //////////////////////////////////////////// CLR
    // 1166: ; //
    // 1167: ; // This is a little different than other memory modify
    // 1168: ; // instructions. It does not load the memory first like
    // 1169: ; // the 6809. It just writes a zero to be more efficient
    // 1170: CLR:
    // 1171: 
    // 1172:   decode pg1_JTA CLR     $4F     ; CLRA (inh)
    // 1173:   decode pg1_R1  A       $4F     ; CLRA (inh)
    // 1174:                                      
    // 1175:   decode pg1_JTA CLR     $5F     ; CLRB (inh)
    // 1176:   decode pg1_R1  B       $5F     ; CLRB (inh)
    // 1177:                            
    // 1178:   decode pg1_JTA CLR     $0F $7F ; CLR (dir ext)
    // 1179:   decode pg1_R1  DMEM_RD $0F $7F ; CLR (dir ext) sets 8bit width
    // 1180:   decode pg1_AR  IDATA   $0F $7F ; CLR (dir ext)
    // 1181:                            
    // 1182:   decode pg1_JTB CLR     $6F     ; CLR (idx)
    // 1183:   decode pg1_R1  DMEM_RD $6F     ; CLR (idx) sets 8bit width
    // 1184:   decode pg1_AR  EA      $6F     ; CLR (idx)
    // 1185: 
    // 1186:   DATA_PASS_B     ZERO 
    // 1187:   DATA_WRITE      R1
    // 1188: 
    // 1189:   SET_DATA_WIDTH  W_R1
    // 1190: 
    // 1191:   CCR_OP_W        OP_ooooXXXX
    // 1192: 
    // 1193:   ADDR_PASS       AR
    // 1194:   DMEM_STORE_W  ; Disabled for inherent addressing modes
    // 1195: 
    // 1196:   JUMP_TABLE_A_NEXT_PC
    // 1197:   micro_op_end
    8'h2a: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 1198: 
    // 1199: ; //////////////////////////////////////////// COM
    // 1200: ; //
    // 1201: COM:
    // 1202:   decode pg1_JTA COM     $43         ; COMA (inh)
    // 1203:   decode pg1_R1  A       $43         ; COMA (inh)
    // 1204:   decode pg1_R2  A       $43         ; COMA (inh)
    // 1205:                                          
    // 1206:   decode pg1_JTA COM     $53         ; COMB (inh)
    // 1207:   decode pg1_R1  B       $53         ; COMB (inh)
    // 1208:   decode pg1_R2  B       $53         ; COMB (inh)
    // 1209:                              
    // 1210:   decode pg1_JTB COM     $03 $63 $73 ; COM (dir idx ext)
    // 1211:   decode pg1_R1  DMEM_RD $03 $63 $73 ; COM (dir idx ext) sets 8bit width
    // 1212:   decode pg1_R2  DMEM_RD $03 $63 $73 ; COM (dir idx ext)
    // 1213: 
    // 1214:   DATA_INVERT_B   R2
    // 1215:   DATA_WRITE      R1
    // 1216: 
    // 1217:   SET_DATA_WIDTH  W_R1
    // 1218: 
    // 1219:   CCR_OP_W        OP_ooooXXXX ; INFO Carry should be set to 1 for 6800 compatibility
    // 1220: 
    // 1221:   ADDR_PASS       EA
    // 1222:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1223: 
    // 1224:   JUMP_TABLE_A_NEXT_PC
    // 1225:   micro_op_end
    8'h2b: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_ADDR_ALU_REG_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h1;  // ONE_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 1226: 
    // 1227: ; //////////////////////////////////////////// DEC
    // 1228: ; //
    // 1229: DEC:
    // 1230:   decode pg1_JTA DEC     $4A         ; DECA (inh)
    // 1231:   decode pg1_R1  A       $4A         ; DECA (inh)
    // 1232:                                          
    // 1233:   decode pg1_JTA DEC     $5A         ; DECB (inh)
    // 1234:   decode pg1_R1  B       $5A         ; DECB (inh)
    // 1235:                              
    // 1236:   decode pg1_JTB DEC     $0A $6A $7A ; DEC (dir idx ext)
    // 1237:   decode pg1_R1  DMEM_RD $0A $6A $7A ; DEC (dir idx ext)
    // 1238: 
    // 1239:   DATA_DEC        R1
    // 1240:   DATA_WRITE      R1
    // 1241: 
    // 1242:   SET_DATA_WIDTH  W_R1
    // 1243:   
    // 1244:   CCR_OP_W        OP_ooooXXXo
    // 1245: 
    // 1246:   ADDR_PASS       EA
    // 1247:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1248: 
    // 1249:   JUMP_TABLE_A_NEXT_PC
    // 1250:   micro_op_end
    8'h2c: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_ADDR_ALU_REG_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h1;  // ONE_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 1251: 
    // 1252: ; //////////////////////////////////////////// INC
    // 1253: ; //
    // 1254: INC:
    // 1255:   decode pg1_JTA INC     $4C         ; INCA (inh)
    // 1256:   decode pg1_R1  A       $4C         ; INCA (inh)
    // 1257:                                          
    // 1258:   decode pg1_JTA INC     $5C         ; INCB (inh)
    // 1259:   decode pg1_R1  B       $5C         ; INCB (inh)
    // 1260:                              
    // 1261:   decode pg1_JTB INC     $0C $6C $7C ; INC (dir idx ext)
    // 1262:   decode pg1_R1  DMEM_RD $0C $6C $7C ; INC (dir idx ext)
    // 1263: 
    // 1264:   DATA_INC        R1
    // 1265:   DATA_WRITE      R1
    // 1266: 
    // 1267:   SET_DATA_WIDTH  W_R1
    // 1268: 
    // 1269:   CCR_OP_W        OP_ooooXXXo
    // 1270: 
    // 1271:   ADDR_PASS       EA
    // 1272:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1273: 
    // 1274:   JUMP_TABLE_A_NEXT_PC
    // 1275:   micro_op_end
    8'h2d: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_ADDR_ALU_REG_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h1;  // ONE_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 1276: 
    // 1277: ; //////////////////////////////////////////// LSR
    // 1278: ; //
    // 1279: LSR:
    // 1280:   decode pg1_JTA LSR     $44         ; LSRA (inh)
    // 1281:   decode pg1_R1  A       $44         ; LSRA (inh)
    // 1282:                                          
    // 1283:   decode pg1_JTA LSR     $54         ; LSRB (inh)
    // 1284:   decode pg1_R1  B       $54         ; LSRB (inh)
    // 1285:                              
    // 1286:   decode pg1_JTB LSR     $04 $64 $74 ; LSR (dir idx ext)
    // 1287:   decode pg1_R1  DMEM_RD $04 $64 $74 ; LSR (dir idx ext)
    // 1288: 
    // 1289:   DATA_RSHIFT_W   ZERO_BIT, R1
    // 1290:   DATA_WRITE      R1
    // 1291: 
    // 1292:   SET_DATA_WIDTH  W_R1
    // 1293: 
    // 1294:   CCR_OP_W        OP_ooooXXoX
    // 1295: 
    // 1296:   ADDR_PASS       EA
    // 1297:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1298: 
    // 1299:   JUMP_TABLE_A_NEXT_PC
    // 1300:   micro_op_end
    8'h2e: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_ADDR_ALU_REG_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h3;  // RSHIFT_A
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h5;  // OP_OOOOXXOX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 1301: 
    // 1302: ; //////////////////////////////////////////// NEG
    // 1303: ; //
    // 1304: NEG:
    // 1305:   decode pg1_JTA NEG     $40         ; NEGA (inh)
    // 1306:   decode pg1_R1  A       $40         ; NEGA (inh)
    // 1307:   decode pg1_R2  A       $40         ; NEGA (inh)
    // 1308:                                          
    // 1309:   decode pg1_JTA NEG     $50         ; NEGB (inh)
    // 1310:   decode pg1_R1  B       $50         ; NEGB (inh)
    // 1311:   decode pg1_R2  B       $50         ; NEGB (inh)
    // 1312:                                          
    // 1313:   decode pg1_JTB NEG     $00 $60 $70 ; NEG (dir idx ext)
    // 1314:   decode pg1_R1  DMEM_RD $00 $60 $70 ; NEG (dir idx ext) sets 8bit width
    // 1315:   decode pg1_R2  DMEM_RD $00 $60 $70 ; NEG (dir idx ext)
    // 1316: 
    // 1317:   DATA_SUB        ZERO, R2
    // 1318:   DATA_WRITE      R1
    // 1319: 
    // 1320:   SET_DATA_WIDTH  W_R1
    // 1321: 
    // 1322:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 1323: 
    // 1324:   ADDR_PASS       EA
    // 1325:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1326: 
    // 1327:   JUMP_TABLE_A_NEXT_PC
    // 1328:   micro_op_end
    8'h2f: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_ADDR_ALU_REG_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 1329: 
    // 1330: ; //////////////////////////////////////////// ROL
    // 1331: ; //
    // 1332: ROL:
    // 1333:   decode pg1_JTA ROL     $49         ; ROLA (inh)
    // 1334:   decode pg1_R1  A       $49         ; ROLA (inh)
    // 1335:                                          
    // 1336:   decode pg1_JTA ROL     $59         ; ROLB (inh)
    // 1337:   decode pg1_R1  B       $59         ; ROLB (inh)
    // 1338:                                          
    // 1339:   decode pg1_JTB ROL     $09 $69 $79 ; ROL (dir idx ext)
    // 1340:   decode pg1_R1  DMEM_RD $09 $69 $79 ; ROL (dir idx ext)
    // 1341: 
    // 1342:   DATA_LSHIFT_W   R1, CARRY_BIT
    // 1343:   DATA_WRITE      R1
    // 1344: 
    // 1345:   SET_DATA_WIDTH  W_R1
    // 1346: 
    // 1347:   CCR_OP_W        OP_ooooXXXX
    // 1348: 
    // 1349:   ADDR_PASS       EA
    // 1350:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1351: 
    // 1352:   JUMP_TABLE_A_NEXT_PC
    // 1353:   micro_op_end
    8'h30: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_ADDR_ALU_REG_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h2;  // LSHIFT_A
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h2;  // CARRY_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 1354: 
    // 1355: ; //////////////////////////////////////////// ROR
    // 1356: ; //
    // 1357: ROR:
    // 1358:   decode pg1_JTA ROR     $46         ; RORA (inh)
    // 1359:   decode pg1_R1  A       $46         ; RORA (inh)
    // 1360:                                                    
    // 1361:   decode pg1_JTA ROR     $56         ; RORB (inh)
    // 1362:   decode pg1_R1  B       $56         ; RORB (inh)
    // 1363:                              
    // 1364:   decode pg1_JTB ROR     $06 $66 $76 ; ROR (dir idx ext)
    // 1365:   decode pg1_R1  DMEM_RD $06 $66 $76 ; ROR (dir idx ext)
    // 1366: 
    // 1367:   DATA_RSHIFT_W   CARRY_BIT, R1
    // 1368:   DATA_WRITE      R1
    // 1369: 
    // 1370:   SET_DATA_WIDTH  W_R1
    // 1371: 
    // 1372:   CCR_OP_W        OP_ooooXXoX
    // 1373: 
    // 1374:   ADDR_PASS       EA
    // 1375:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1376: 
    // 1377:   JUMP_TABLE_A_NEXT_PC
    // 1378:   micro_op_end
    8'h31: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_ADDR_ALU_REG_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h3;  // RSHIFT_A
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h5;  // OP_OOOOXXOX
      CV_DATA_ALU_COND_SEL_O = 2'h2;  // CARRY_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 1379: 
    // 1380: ; //////////////////////////////////////////// TST
    // 1381: ; //
    // 1382: TST:
    // 1383:   decode pg1_JTA TST     $4D         ; TSTA (inh)
    // 1384:   decode pg1_R1  A       $4D         ; TSTA (inh)
    // 1385:                                          
    // 1386:   decode pg1_JTA TST     $5D         ; TSTB (inh)
    // 1387:   decode pg1_R1  B       $5D         ; TSTB (inh)
    // 1388:                              
    // 1389:   decode pg1_JTB TST     $0D $6D $7D ; TST (dir idx ext)
    // 1390:   decode pg1_R1  DMEM_RD $0D $6D $7D ; TST (dir idx ext)
    // 1391: 
    // 1392:   DATA_PASS_A     R1 ; Pass A, B or DMEM
    // 1393: 
    // 1394:   SET_DATA_WIDTH  W_R1
    // 1395: 
    // 1396:   CCR_OP_W        OP_ooooXXXo
    // 1397: 
    // 1398:   JUMP_TABLE_A_NEXT_PC
    // 1399:   micro_op_end
    8'h32: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 1400: 
    // 1401: ; //
    // 1402: ; ////////////////////////////////////////////////////////////////////////////
    // 1403: 
    // 1404: 
    // 1405: 
    // 1406: ; ////////////////////////////////////////////////////////////////////////////
    // 1407: ;                        JUMP & BRANCH INSTRUCTIONS
    // 1408: ; ////////////////////////////////////////////////////////////////////////////
    // 1409: ; //
    // 1410: 
    // 1411: ; //////////////////////////////////////////// BRANCH
    // 1412: ; //
    // 1413: BRANCH:
    // 1414:   decode pg1_JTA BRANCH $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1415:   decode pg1_JTB JMP    $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1416:   decode pg1_R1  PC     $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1417:   decode pg1_R2  EA     $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1418:                                             
    // 1419:   decode pg1_JTA BRANCH $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1420:   decode pg1_JTB JMP    $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1421:   decode pg1_R1  PC     $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1422:   decode pg1_R2  EA     $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1423:                                             
    // 1424:   decode pg1_JTA BRANCH $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1425:   decode pg1_JTB JMP    $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1426:   decode pg1_R1  PC     $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1427:   decode pg1_R2  EA     $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1428:                                             
    // 1429:   decode pg1_JTA BRANCH $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1430:   decode pg1_JTB JMP    $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1431:   decode pg1_R1  PC     $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1432:   decode pg1_R2  EA     $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1433:                                             
    // 1434:   decode pg1_JTA BRANCH $16             ; LBRA On page 1!
    // 1435:   decode pg1_JTB JMP    $16             ; LBRA
    // 1436:   decode pg1_R1  PC     $16             ; LBRA 
    // 1437:   decode pg1_R2  EA     $16             ; LBRA 
    // 1438:                 
    // 1439:   decode pg1_JTA BRANCH $8D $17         ; BSR LBSR // FIXME could do this without JUMP_TABLE_A
    // 1440:   decode pg1_JTB JSR    $8D $17         ; BSR LBSR // FIXME check if smaller area
    // 1441:   decode pg1_R1  PC     $8D $17         ; BSR LBSR
    // 1442:   decode pg1_R2  EA     $8D $17         ; BSR LBSR
    // 1443:   decode pg1_AR  S      $8D $17         ; BSR LBSR
    // 1444:                             
    // 1445: ; Another LBRA hidden on Page 2!
    // 1446:   decode pg2_JTA BRANCH $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1447:   decode pg2_JTB JMP    $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1448:   decode pg2_R1  PC     $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1449:   decode pg2_R2  EA     $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1450:                                                                   
    // 1451:   decode pg2_JTA BRANCH $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1452:   decode pg2_JTB JMP    $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1453:   decode pg2_R1  PC     $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1454:   decode pg2_R2  EA     $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1455:                                                                   
    // 1456:   decode pg2_JTA BRANCH $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1457:   decode pg2_JTB JMP    $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1458:   decode pg2_R1  PC     $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1459:   decode pg2_R2  EA     $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1460:                                                                   
    // 1461:   decode pg2_JTA BRANCH $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1462:   decode pg2_JTB JMP    $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1463:   decode pg2_R1  PC     $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1464:   decode pg2_R2  EA     $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1465: 
    // 1466:   DATA_ADD        R1, IDATA ; PC + signed offset
    // 1467:   DATA_WRITE      EA
    // 1468: 
    // 1469:   SET_DATA_WIDTH  W_R1
    // 1470: 
    // 1471:   IF              BRANCH_COND ; only valid in a JTA word
    // 1472:   BRANCH_TABLE_B
    // 1473:   micro_op_end
    8'h33: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h6;  // IDATA
      CV_DATA_ALU_WR_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h8;  // BRANCH_COND
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
    end


    // 1474: 
    // 1475: ; //////////////////////////////////////////// NOP
    // 1476: ; //
    // 1477: ; Fall through ^^^
    // 1478: NOP:
    // 1479: GO_NEW_PC:
    // 1480:   decode pg1_JTA NOP $12 ; NOP(inh)
    // 1481: 
    // 1482:   JUMP_TABLE_A_NEXT_PC
    // 1483:   micro_op_end
    8'h34: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
    end


    // 1484: 
    // 1485: ; //////////////////////////////////////////// JMP
    // 1486: ; //
    // 1487: JMP:
    // 1488:   decode pg1_JTA JMP   $0E $7E ; JMP (dir ext)
    // 1489:   decode pg1_R1  PC    $0E $7E ; JMP (dir ext)
    // 1490:   decode pg1_R2  IDATA $0E $7E ; JMP (dir ext)
    // 1491:                                    
    // 1492:   decode pg1_JTB JMP   $6E     ; JMP (idx)
    // 1493:   decode pg1_R1  PC    $6E     ; JMP (idx)
    // 1494:   decode pg1_R2  EA    $6E     ; JMP (idx)
    // 1495: 
    // 1496:   DATA_PASS_B     R2 ; IDATA or EA
    // 1497:   DATA_WRITE      R1 ; PC
    // 1498: 
    // 1499:   JUMP            GO_NEW_PC ; PC must be written before "JUMP_TABLE_A_NEXT_PC"
    // 1500:   micro_op_end
    8'h35: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h34;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 1501: 
    // 1502: 
    // 1503: ; ////////////////////////////////////////////////////////////////////////////
    // 1504: 
    // 1505: 
    // 1506: 
    // 1507: ; ////////////////////////////////////////////////////////////////////////////
    // 1508: ;                        STACK INSTRUCTIONS
    // 1509: ; ////////////////////////////////////////////////////////////////////////////
    // 1510: ; //
    // 1511: 
    // 1512: 
    // 1513: ; //////////////////////////////////////////// JSR
    // 1514: ; //
    // 1515: JSR:
    // 1516:   decode pg1_JTA JSR   $9D $BD ; JSR (dir ext)
    // 1517:   decode pg1_R1  PC    $9D $BD ; JSR (dir ext)
    // 1518:   decode pg1_R2  IDATA $9D $BD ; JSR (dir ext)
    // 1519:   decode pg1_AR  S     $9D $BD ; JSR (dir ext)
    // 1520:                                  
    // 1521:   decode pg1_JTB JSR   $AD     ; JSR (idx)
    // 1522:   decode pg1_R1  PC    $AD     ; JSR (idx)
    // 1523:   decode pg1_R2  EA    $AD     ; JSR (idx)
    // 1524:   decode pg1_AR  S     $AD     ; JSR (idx)
    // 1525: 
    // 1526:   DATA_PASS_A     R1 ; PC
    // 1527: 
    // 1528:   SET_DATA_WIDTH  W_R1
    // 1529: 
    // 1530:   STACK_PUSH      AR
    // 1531:   DMEM_STORE_W
    // 1532: 
    // 1533:   JUMP            JMP 
    // 1534:   micro_op_end
    8'h36: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h35;  // JMP
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
      CV_STACK_OP_O = 2'h2;  // STACK_OP_PUSH
    end


    // 1535: 
    // 1536: ; //////////////////////////////////////////// RTS
    // 1537: ; //
    // 1538: RTS:
    // 1539:   decode pg1_JTA RTS      $39 ; RTS
    // 1540:   decode pg1_R1  PC       $39 ; RTS
    // 1541:   decode pg1_R2  DMEM_RD  $39 ; RTS
    // 1542:   decode pg1_AR  S        $39 ; RTS
    // 1543: 
    // 1544:   SET_DATA_WIDTH  W_R1
    // 1545:   
    // 1546:   STACK_PULL      AR
    // 1547:   DMEM_LOAD_W
    // 1548:   
    // 1549:   JUMP            JMP
    // 1550:   micro_op_end
    8'h37: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h35;  // JMP
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1551: 
    // 1552: ; //////////////////////////////////////////// RTI
    // 1553: ; //
    // 1554: RTI:
    // 1555:   decode pg1_JTA RTI      $3B ; RTI
    // 1556:   decode pg1_R1  PC       $3B ; RTI
    // 1557:   decode pg1_R2  DMEM_RD  $3B ; RTI
    // 1558:   decode pg1_AR  S        $3B ; RTI
    // 1559:   
    // 1560:   STACK_PULL      ZERO  ; Prime the decode pipeline!
    // 1561:   micro_op_end
    8'h38: begin
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1562: 
    // 1563:   SET_DATA_WIDTH  W_STACK_REG
    // 1564:   
    // 1565:   STACK_PULL      AR
    // 1566:   DMEM_LOAD_W
    // 1567:   micro_op_end
    8'h39: begin
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1568: 
    // 1569: RTI_CCR:
    // 1570:   DATA_PASS_B     DMEM_RD
    // 1571:   DATA_WRITE      STACK_REG
    // 1572: 
    // 1573:   CCR_OP_W        OP_XXXXXXXX ; FIXME get rid of this requirement
    // 1574:   micro_op_end
    8'h3a: begin
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'h0;  // STACK_REG
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 1575: 
    // 1576: RTI_TEST_E:
    // 1577:   IF_NOT          E_SET
    // 1578:   BRANCH          RTS
    // 1579:   micro_op_end
    8'h3b: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h37;  // RTS
      CV_MICRO_SEQ_COND_SEL_O = 4'h4;  // E_SET
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 1580: 
    // 1581: RTI_PUL_ALL:
    // 1582:   SET_DATA_WIDTH  W_STACK_REG
    // 1583:   
    // 1584:   STACK_PULL      AR
    // 1585:   DMEM_LOAD_W
    // 1586:   
    // 1587:   JUMP            PUL_LOOP
    // 1588:   micro_op_end
    8'h3c: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h3f;  // PUL_LOOP
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1589: 
    // 1590: 
    // 1591: ; //////////////////////////////////////////// PULS PULU
    // 1592: ; //
    // 1593: PUL:
    // 1594:   decode pg1_JTA PUL  $35 ; PULS
    // 1595:   decode pg1_AR  S    $35 ; PULS
    // 1596: 
    // 1597:   decode pg1_JTA PUL  $37 ; PULU
    // 1598:   decode pg1_AR  U    $37 ; PULU
    // 1599: 
    // 1600:   
    // 1601:   STACK_PULL      ZERO  ; Prime the decode pipeline!
    // 1602:   
    // 1603:   IF              STACK_DONE
    // 1604:   BRANCH          NOP
    // 1605:   micro_op_end
    8'h3d: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h34;  // NOP
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1606:   
    // 1607:   SET_DATA_WIDTH  W_STACK_REG
    // 1608:   
    // 1609:   STACK_PULL      AR
    // 1610:   DMEM_LOAD_W
    // 1611:   
    // 1612:   IF              STACK_DONE
    // 1613:   BRANCH          PUL_DONE
    // 1614:   micro_op_end
    8'h3e: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h40;  // PUL_DONE
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1615: 
    // 1616: PUL_LOOP:
    // 1617:   DATA_PASS_B     DMEM_RD
    // 1618:   DATA_WRITE      STACK_REG
    // 1619: 
    // 1620:   CCR_OP_W        OP_XXXXXXXX ; FIXME get rid of this requirement
    // 1621:   
    // 1622:   SET_DATA_WIDTH  W_STACK_REG
    // 1623: 
    // 1624:   STACK_PULL      AR
    // 1625:   DMEM_LOAD_W
    // 1626: 
    // 1627:   IF_NOT          STACK_DONE
    // 1628:   BRANCH          PUL_LOOP
    // 1629:   micro_op_end
    8'h3f: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h3f;  // PUL_LOOP
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'h0;  // STACK_REG
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1630: 
    // 1631: PUL_DONE:
    // 1632:   DATA_PASS_B     DMEM_RD
    // 1633:   DATA_WRITE      STACK_REG
    // 1634: 
    // 1635:   CCR_OP_W        OP_XXXXXXXX ; FIXME get rid of this requirement
    // 1636: 
    // 1637:   JUMP            GO_NEW_PC ; PC must be written before "JUMP_TABLE_A_NEXT_PC" FIXME?
    // 1638:   micro_op_end
    8'h40: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h34;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'h0;  // STACK_REG
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 1639: 
    // 1640: 
    // 1641: ; //////////////////////////////////////////// PSHS PSHU
    // 1642: ; //
    // 1643: PSH:
    // 1644:   decode pg1_JTA PSH   $34 ; PSHS
    // 1645:   decode pg1_AR  S     $34 ; PSHS
    // 1646: 
    // 1647:   decode pg1_JTA PSH   $36 ; PSHU
    // 1648:   decode pg1_AR  U     $36 ; PSHU
    // 1649:   
    // 1650:   STACK_PUSH      ZERO  ; Prime the decode pipeline!
    // 1651: 
    // 1652:   IF              STACK_DONE
    // 1653:   BRANCH          NOP
    // 1654:   micro_op_end
    8'h41: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h34;  // NOP
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_STACK_OP_O = 2'h2;  // STACK_OP_PUSH
    end


    // 1655:   
    // 1656: PSH_LOOP:
    // 1657:   DATA_PASS_A     STACK_REG
    // 1658:   
    // 1659:   SET_DATA_WIDTH  W_STACK_REG
    // 1660: 
    // 1661:   STACK_PUSH      AR
    // 1662:   DMEM_STORE_W
    // 1663: 
    // 1664:   IF_NOT          STACK_DONE
    // 1665:   BRANCH          PSH_LOOP
    // 1666:   micro_op_end
    8'h42: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h42;  // PSH_LOOP
      CV_DATA_ALU_A_SEL_O = 4'h0;  // STACK_REG
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
      CV_STACK_OP_O = 2'h2;  // STACK_OP_PUSH
    end


    // 1667: 
    // 1668:   JUMP_TABLE_A_NEXT_PC
    // 1669:   micro_op_end
    8'h43: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
    end


    // 1670: 
    // 1671: 
    // 1672: ; ////////////////////////////////////////////////////////////////////////////
    // 1673: 
    // 1674: 
    // 1675:   ORG  $FF
    // 1676: 
    // 1677: TRAP:
    // 1678: 
    // 1679:   JUMP            TRAP
    // 1680:   micro_op_end
    8'hff: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'hff;  // TRAP
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 1681: 
    default: begin
      //
      // Control Logic Defaults
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h0;  // INTERRUPT
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'hf;  // ZERO
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_DATA_ALU_SAU_EN_O = 1'h0;  // FALSE
      CV_CCR_OP_O = 4'h0;  // OP_OOOOOOOO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_DMEM_OP_O = 2'h0;  // DMEM_OP_IDLE
      CV_STACK_OP_O = 2'h0;  // STACK_OP_IDLE
    end
  endcase
end

/////////////////////////////////////////////////////////////////////////////

endmodule
