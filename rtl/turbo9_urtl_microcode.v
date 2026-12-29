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
    // 0126:   ; JTB is INTERRUPT_GO_VEC (SWI decode, hardware dispatch) or INTERRUPT_CWAI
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
    // 0132: INTERRUPT_CWAI:
    // 0133:   IF_NOT          INTERRUPT_REQ
    // 0134:   BRANCH          INTERRUPT_CWAI
    // 0135:   micro_op_end
    8'h03: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h3;  // INTERRUPT_CWAI
      CV_MICRO_SEQ_COND_SEL_O = 4'h7;  // INTERRUPT_REQ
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
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h33;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0155: 
    // 0156: 
    // 0157: ; ////////////////////////////////////////////////////////////////////////////
    // 0158: ;                           LOAD ADDRESSING MODES
    // 0159: ; ////////////////////////////////////////////////////////////////////////////
    // 0160: ; //
    // 0161: LD_DIR_EXT:
    // 0162:   decode pg1_JTA LD_DIR_EXT $99 $B9 ; ADCA (dir ext)
    // 0163:   decode pg1_JTA LD_DIR_EXT $D9 $F9 ; ADCB (dir ext)
    // 0164:   ;                               
    // 0165:   decode pg1_JTA LD_DIR_EXT $9B $BB ; ADDA (dir ext)
    // 0166:   decode pg1_JTA LD_DIR_EXT $DB $FB ; ADDB (dir ext)
    // 0167:   decode pg1_JTA LD_DIR_EXT $D3 $F3 ; ADDD (dir ext)
    // 0168: ; //                              
    // 0169:   decode pg1_JTA LD_DIR_EXT $94 $B4 ; ANDA (dir ext)
    // 0170:   decode pg1_JTA LD_DIR_EXT $D4 $F4 ; ANDB (dir ext)
    // 0171: ; //                              
    // 0172:   decode pg1_JTA LD_DIR_EXT $08 $78 ; ASL LSL (dir ext)
    // 0173: ; //                              
    // 0174:   decode pg1_JTA LD_DIR_EXT $07 $77 ; ASR (dir ext)
    // 0175: ; //                              
    // 0176:   decode pg1_JTA LD_DIR_EXT $95 $B5 ; BITA (dir ext)
    // 0177:   decode pg1_JTA LD_DIR_EXT $D5 $F5 ; BITB (dir ext)
    // 0178: ; //                              
    // 0179:   decode pg1_JTA LD_DIR_EXT $91 $B1 ; CMPA (dir ext)
    // 0180:   decode pg1_JTA LD_DIR_EXT $D1 $F1 ; CMPB (dir ext)
    // 0181:   decode pg2_JTA LD_DIR_EXT $93 $B3 ; CMPD (dir ext)
    // 0182:   decode pg3_JTA LD_DIR_EXT $9C $BC ; CMPS (dir ext)
    // 0183:   decode pg3_JTA LD_DIR_EXT $93 $B3 ; CMPU (dir ext)
    // 0184:   decode pg1_JTA LD_DIR_EXT $9C $BC ; CMPX (dir ext)
    // 0185:   decode pg2_JTA LD_DIR_EXT $9C $BC ; CMPY (dir ext)
    // 0186: ; //                              
    // 0187:   decode pg1_JTA LD_DIR_EXT $03 $73 ; COM (dir ext)
    // 0188: ; //                              
    // 0189:   decode pg1_JTA LD_DIR_EXT $0A $7A ; DEC (dir ext)
    // 0190: ; //                              
    // 0191:   decode pg1_JTA LD_DIR_EXT $98 $B8 ; EORA (dir ext)
    // 0192:   decode pg1_JTA LD_DIR_EXT $D8 $F8 ; EORB (dir ext)
    // 0193: ; //                              
    // 0194:   decode pg1_JTA LD_DIR_EXT $0C $7C ; INC (dir ext)
    // 0195: ; //                              
    // 0196:   decode pg1_JTA LD_DIR_EXT $96 $B6 ; LDA (dir ext)
    // 0197:   decode pg1_JTA LD_DIR_EXT $D6 $F6 ; LDB (dir ext)
    // 0198:   decode pg1_JTA LD_DIR_EXT $DC $FC ; LDD (dir ext)
    // 0199:   decode pg2_JTA LD_DIR_EXT $DE $FE ; LDS (dir ext)
    // 0200:   decode pg1_JTA LD_DIR_EXT $DE $FE ; LDU (dir ext)
    // 0201:   decode pg1_JTA LD_DIR_EXT $9E $BE ; LDX (dir ext)
    // 0202:   decode pg2_JTA LD_DIR_EXT $9E $BE ; LDY (dir ext)
    // 0203: ; //                              
    // 0204:   decode pg1_JTA LD_DIR_EXT $04 $74 ; LSR (dir ext)
    // 0205: ; //                              
    // 0206:   decode pg1_JTA LD_DIR_EXT $00 $70 ; NEG (dir ext)
    // 0207: ; //                              
    // 0208:   decode pg1_JTA LD_DIR_EXT $9A $BA ; ORA (dir ext)
    // 0209:   decode pg1_JTA LD_DIR_EXT $DA $FA ; ORB (dir ext)
    // 0210: ; //                              
    // 0211:   decode pg1_JTA LD_DIR_EXT $09 $79 ; ROL (dir ext)
    // 0212:   decode pg1_JTA LD_DIR_EXT $06 $76 ; ROR (dir ext)
    // 0213: ; //                              
    // 0214:   decode pg1_JTA LD_DIR_EXT $92 $B2 ; SBCA (dir ext)
    // 0215:   decode pg1_JTA LD_DIR_EXT $D2 $F2 ; SBCB (dir ext)
    // 0216: ; //                              
    // 0217:   decode pg1_JTA LD_DIR_EXT $90 $B0 ; SUBA (dir ext)
    // 0218:   decode pg1_JTA LD_DIR_EXT $D0 $F0 ; SUBB (dir ext)
    // 0219:   decode pg1_JTA LD_DIR_EXT $93 $B3 ; SUBD (dir ext)
    // 0220: ; //                              
    // 0221:   decode pg1_JTA LD_DIR_EXT $0D $7D ; TST (dir ext)
    // 0222: 
    // 0223:   DATA_PASS_B     IDATA
    // 0224:   DATA_WRITE      EA
    // 0225: 
    // 0226:   SET_DATA_WIDTH  W_R1
    // 0227: 
    // 0228:   ADDR_PASS       IDATA
    // 0229:   DMEM_LOAD_W
    // 0230: 
    // 0231:   JUMP_TABLE_B
    // 0232:   micro_op_end
    8'h06: begin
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


    // 0233: 
    // 0234: 
    // 0235: LD_INDEXED:
    // 0236:   decode pg1_JTA LD_INDEXED $A9 ; ADCA (idx)
    // 0237:   decode pg1_JTA LD_INDEXED $E9 ; ADCB (idx)
    // 0238: ; //                            
    // 0239:   decode pg1_JTA LD_INDEXED $AB ; ADDA (idx)
    // 0240:   decode pg1_JTA LD_INDEXED $EB ; ADDB (idx)
    // 0241:   decode pg1_JTA LD_INDEXED $E3 ; ADDD (idx)
    // 0242: ; //                            
    // 0243:   decode pg1_JTA LD_INDEXED $A4 ; ANDA (idx)
    // 0244:   decode pg1_JTA LD_INDEXED $E4 ; ANDB (idx)
    // 0245: ; //                            
    // 0246:   decode pg1_JTA LD_INDEXED $68 ; ASL LSL (idx)
    // 0247: ; //                            
    // 0248:   decode pg1_JTA LD_INDEXED $67 ; ASR (idx)
    // 0249: ; //                            
    // 0250:   decode pg1_JTA LD_INDEXED $A5 ; BITA (idx)
    // 0251:   decode pg1_JTA LD_INDEXED $E5 ; BITB (idx)
    // 0252: ; //                            
    // 0253:   decode pg1_JTA LD_INDEXED $A1 ; CMPA (idx)
    // 0254:   decode pg1_JTA LD_INDEXED $E1 ; CMPB (idx)
    // 0255:   decode pg2_JTA LD_INDEXED $A3 ; CMPD (idx)
    // 0256:   decode pg3_JTA LD_INDEXED $AC ; CMPS (idx)
    // 0257:   decode pg3_JTA LD_INDEXED $A3 ; CMPU (idx)
    // 0258:   decode pg1_JTA LD_INDEXED $AC ; CMPX (idx)
    // 0259:   decode pg2_JTA LD_INDEXED $AC ; CMPY (idx)
    // 0260: ; //                            
    // 0261:   decode pg1_JTA LD_INDEXED $63 ; COM (idx)
    // 0262: ; //                            
    // 0263:   decode pg1_JTA LD_INDEXED $6A ; DEC (idx)
    // 0264: ; //                            
    // 0265:   decode pg1_JTA LD_INDEXED $A8 ; EORA (idx)
    // 0266:   decode pg1_JTA LD_INDEXED $E8 ; EORB (idx)
    // 0267: ; //                            
    // 0268:   decode pg1_JTA LD_INDEXED $6C ; INC (idx)
    // 0269: ; //                            
    // 0270:   decode pg1_JTA LD_INDEXED $A6 ; LDA (idx)
    // 0271:   decode pg1_JTA LD_INDEXED $E6 ; LDB (idx)
    // 0272:   decode pg1_JTA LD_INDEXED $EC ; LDD (idx)
    // 0273:   decode pg2_JTA LD_INDEXED $EE ; LDS (idx)
    // 0274:   decode pg1_JTA LD_INDEXED $EE ; LDU (idx)
    // 0275:   decode pg1_JTA LD_INDEXED $AE ; LDX (idx)
    // 0276:   decode pg2_JTA LD_INDEXED $AE ; LDY (idx)
    // 0277: ; //                            
    // 0278:   decode pg1_JTA LD_INDEXED $64 ; LSR (idx)
    // 0279: ; //                            
    // 0280:   decode pg1_JTA LD_INDEXED $60 ; NEG (idx)
    // 0281: ; //                            
    // 0282:   decode pg1_JTA LD_INDEXED $AA ; ORA (idx)
    // 0283:   decode pg1_JTA LD_INDEXED $EA ; ORB (idx)
    // 0284: ; //                            
    // 0285:   decode pg1_JTA LD_INDEXED $69 ; ROL (idx)
    // 0286:   decode pg1_JTA LD_INDEXED $66 ; ROR (idx)
    // 0287: ; //                            
    // 0288:   decode pg1_JTA LD_INDEXED $A2 ; SBCA (idx)
    // 0289:   decode pg1_JTA LD_INDEXED $E2 ; SBCB (idx)
    // 0290: ; //                            
    // 0291:   decode pg1_JTA LD_INDEXED $A0 ; SUBA (idx)
    // 0292:   decode pg1_JTA LD_INDEXED $E0 ; SUBB (idx)
    // 0293:   decode pg1_JTA LD_INDEXED $A3 ; SUBD (idx)
    // 0294: ; //                            
    // 0295:   decode pg1_JTA LD_INDEXED $6D ; TST (idx)
    // 0296:   
    // 0297:   SET_DATA_WIDTH  W_R1_OR_IND
    // 0298: 
    // 0299:   ADDR_INX_OR_LOAD_IND ; JTA word only (postbyte read live)
    // 0300:   DMEM_LOAD_W ; LOAD_IND can override
    // 0301: 
    // 0302:   IF_NOT          INDIRECT
    // 0303:   BRANCH_TABLE_B
    // 0304:   micro_op_end
    8'h07: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_ADDR_ALU_REG_SEL_O = 4'h0;  // INDEXED
      CV_DATA_WIDTH_SEL_O = 3'h1;  // W_R1_OR_IND
      CV_MICRO_SEQ_COND_SEL_O = 4'h1;  // INDIRECT
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
    end


    // 0305: 
    // 0306: LD_INDIRECT:
    // 0307:   DATA_PASS_B     DMEM_RD
    // 0308:   DATA_WRITE      EA
    // 0309:   
    // 0310:   SET_DATA_WIDTH  W_R1
    // 0311: 
    // 0312:   ADDR_PASS       DMEM_RD
    // 0313:   DMEM_LOAD_W
    // 0314: 
    // 0315:   JUMP_TABLE_B
    // 0316:   micro_op_end
    8'h08: begin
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


    // 0317: ; //
    // 0318: ; ////////////////////////////////////////////////////////////////////////////
    // 0319: 
    // 0320: 
    // 0321: ; ////////////////////////////////////////////////////////////////////////////
    // 0322: ;                           STORE ADDRESSING MODES
    // 0323: ; ////////////////////////////////////////////////////////////////////////////
    // 0324: ; //
    // 0325: ST_INDEXED:
    // 0326:   decode pg1_JTA ST_INDEXED $6F ; CLR(idx)
    // 0327: ; //                                
    // 0328:   decode pg1_JTA ST_INDEXED $6E ; JMP(idx)
    // 0329: ; //                                
    // 0330:   decode pg1_JTA ST_INDEXED $AD ; JSR (idx)
    // 0331: ; //                                
    // 0332:   decode pg1_JTA ST_INDEXED $32 ; LEAS(inh)
    // 0333:   decode pg1_JTA ST_INDEXED $33 ; LEAU(inh)
    // 0334:   decode pg1_JTA ST_INDEXED $30 ; LEAX(inh)
    // 0335:   decode pg1_JTA ST_INDEXED $31 ; LEAY(inh)
    // 0336: ; //                                
    // 0337:   decode pg1_JTA ST_INDEXED $A7 ; STA (idx)
    // 0338:   decode pg1_JTA ST_INDEXED $E7 ; STB (idx)
    // 0339:   decode pg1_JTA ST_INDEXED $ED ; STD (idx)
    // 0340:   decode pg2_JTA ST_INDEXED $EF ; STS (idx)
    // 0341:   decode pg1_JTA ST_INDEXED $EF ; STU (idx)
    // 0342:   decode pg1_JTA ST_INDEXED $AF ; STX (idx)
    // 0343:   decode pg2_JTA ST_INDEXED $AF ; STY (idx)
    // 0344:   
    // 0345:   SET_DATA_WIDTH  W_R1_OR_IND
    // 0346: 
    // 0347:   ADDR_INX_OR_LOAD_IND ; JTA word only (postbyte read live)
    // 0348: 
    // 0349:   IF_NOT          INDIRECT
    // 0350:   BRANCH_TABLE_B
    // 0351:   micro_op_end
    8'h09: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_ADDR_ALU_REG_SEL_O = 4'h0;  // INDEXED
      CV_DATA_WIDTH_SEL_O = 3'h1;  // W_R1_OR_IND
      CV_MICRO_SEQ_COND_SEL_O = 4'h1;  // INDIRECT
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0352: 
    // 0353: ST_INDIRECT:
    // 0354:   DATA_PASS_B     DMEM_RD
    // 0355:   DATA_WRITE      EA
    // 0356:   
    // 0357:   JUMP_TABLE_B
    // 0358:   micro_op_end
    8'h0a: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0359: 
    // 0360: ; //
    // 0361: ; ////////////////////////////////////////////////////////////////////////////
    // 0362: 
    // 0363: 
    // 0364: ; ////////////////////////////////////////////////////////////////////////////
    // 0365: ;                           INHERENT INSTRUCTIONS
    // 0366: ; ////////////////////////////////////////////////////////////////////////////
    // 0367: ; //
    // 0368: 
    // 0369: ; //////////////////////////////////////////// ABX
    // 0370: ; //
    // 0371: ABX:
    // 0372:   decode pg1_JTA ABX $3A ; ABX(inh)
    // 0373:   decode pg1_R1  X   $3A ; ABX(inh)
    // 0374:   decode pg1_R2  B   $3A ; ABX(inh)
    // 0375: 
    // 0376:   DATA_ADD        R1, R2
    // 0377:   DATA_WRITE      R1
    // 0378: 
    // 0379:   JUMP_TABLE_A_NEXT_PC
    // 0380:   micro_op_end
    8'h0b: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0381: 
    // 0382: ; //////////////////////////////////////////// EXG / TFR
    // 0383: ; //
    // 0384: EXG:
    // 0385:   decode pg1_JTA EXG $1E      ; EXG(inh)
    // 0386:   decode pg1_JTB EXG_DONE $1E ; EXG(inh)
    // 0387: ; R1 = postbyte[7:0] $1E      ; EXG(inh)
    // 0388: ; R2 = postbyte[3:0] $1E      ; EXG(inh)
    // 0389: 
    // 0390:   decode pg1_JTA TFR $1F       ; TFR(inh)
    // 0391:   decode pg1_JTB GO_NEW_PC $1F ; TFR(inh)
    // 0392: ; R1 = postbyte[7:0] $1F       ; TFR(inh)
    // 0393: ; R2 = postbyte[3:0] $1F       ; TFR(inh)
    // 0394:   
    // 0395:   DATA_PASS_A     R2
    // 0396:   DATA_WRITE      EA
    // 0397:   micro_op_end
    8'h0c: begin
      CV_DATA_ALU_A_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0398: 
    // 0399: TFR:
    // 0400:   DATA_PASS_A     R1
    // 0401:   DATA_WRITE      R2
    // 0402:   
    // 0403:   CCR_OP_W        OP_XXXXXXXX ; Just in case CCR is destination
    // 0404:   
    // 0405:   JUMP_TABLE_B    ; TFR -> GO_NEW_PC, EXG -> EXG_DONE
    // 0406:   micro_op_end
    8'h0d: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0407: 
    // 0408: EXG_DONE:
    // 0409:   DATA_PASS_A     EA
    // 0410:   DATA_WRITE      R1
    // 0411: 
    // 0412:   CCR_OP_W        OP_XXXXXXXX ; Just in case CCR is destination
    // 0413: 
    // 0414:   JUMP            GO_NEW_PC ; Just in case PC is destination
    // 0415:   micro_op_end
    8'h0e: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h33;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0416: 
    // 0417: 
    // 0418: 
    // 0419: ; //////////////////////////////////////////// LEA S or U
    // 0420: ; //
    // 0421: LEA_SU:
    // 0422:   decode pg1_JTB LEA_SU $32 ; LEAS(inh)
    // 0423:   decode pg1_R1  S      $32 ; LEAS(inh)
    // 0424:                             
    // 0425:   decode pg1_JTB LEA_SU $33 ; LEAU(inh)
    // 0426:   decode pg1_R1  U      $33 ; LEAU(inh)
    // 0427: 
    // 0428:   DATA_PASS_B     EA
    // 0429:   DATA_WRITE      R1
    // 0430: 
    // 0431:   JUMP_TABLE_A_NEXT_PC
    // 0432:   micro_op_end
    8'h0f: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h4;  // EA
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0433: 
    // 0434: ; //////////////////////////////////////////// LEA X or Y
    // 0435: ; //
    // 0436: LEA_XY:
    // 0437:   decode pg1_JTB LEA_XY $30 ; LEAX(inh)
    // 0438:   decode pg1_R1  X      $30 ; LEAX(inh)
    // 0439:                             
    // 0440:   decode pg1_JTB LEA_XY $31 ; LEAY(inh)
    // 0441:   decode pg1_R1  Y      $31 ; LEAY(inh)
    // 0442: 
    // 0443:   DATA_PASS_B     EA
    // 0444:   DATA_WRITE      R1
    // 0445: 
    // 0446:   SET_DATA_WIDTH  W_R1
    // 0447: 
    // 0448:   CCR_OP_W        OP_oooooXoo 
    // 0449: 
    // 0450:   JUMP_TABLE_A_NEXT_PC
    // 0451:   micro_op_end
    8'h10: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h4;  // EA
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h1;  // OP_OOOOOXOO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0452: 
    // 0453: ; //////////////////////////////////////////// EMUL EMULS IDIV EDIV EDIVS IDIVS FDIV
    // 0454: ; //
    // 0455: SAU16:
    // 0456:   decode pg1_JTA SAU16 $14 ; EMUL (inh)
    // 0457:   decode pg1_R2  Y     $14 ; EMUL (inh)
    // 0458:   decode pg1_R1  D     $14 ; EMUL (inh)
    // 0459: 
    // 0460:   decode pg1_JTA SAU16 $15 ; EMULS (inh)
    // 0461:   decode pg1_R2  Y     $15 ; EMULS (inh)
    // 0462:   decode pg1_R1  D     $15 ; EMULS (inh)
    // 0463: 
    // 0464:   decode pg1_JTA SAU16 $18 ; IDIV (inh)
    // 0465:   decode pg1_R2  D     $18 ; IDIV (inh)
    // 0466:   decode pg1_R1  X     $18 ; IDIV (inh)
    // 0467: 
    // 0468:   decode pg2_JTA SAU16 $14 ; EDIV (inh)
    // 0469:   decode pg2_R2  D     $14 ; EDIV (inh)
    // 0470:   decode pg2_R1  Y     $14 ; EDIV (inh)
    // 0471:  
    // 0472:   decode pg2_JTA SAU16 $15 ; EDIVS (inh)
    // 0473:   decode pg2_R2  D     $15 ; EDIVS (inh)
    // 0474:   decode pg2_R1  Y     $15 ; EDIVS (inh)
    // 0475:   
    // 0476:   decode pg2_JTA SAU16 $19 ; FDIV (inh)
    // 0477:   decode pg2_R2  D     $19 ; FDIV (inh)
    // 0478:   decode pg2_R1  X     $19 ; FDIV (inh)
    // 0479: 
    // 0480:   decode pg2_JTA SAU16 $18 ; IDIVS (inh)
    // 0481:   decode pg2_R2  D     $18 ; IDIVS (inh)
    // 0482:   decode pg2_R1  X     $18 ; IDIVS (inh)
    // 0483: 
    // 0484:   DATA_SAU_EN
    // 0485: 
    // 0486:   IF_NOT          SAU_DONE
    // 0487:   BRANCH          SAU16
    // 0488:   micro_op_end
    8'h11: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h11;  // SAU16
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_MICRO_SEQ_COND_SEL_O = 4'h3;  // SAU_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0489: 
    // 0490: SAU16_DONE:
    // 0491: 
    // 0492:   DATA_SAU_DONE
    // 0493:   DATA_WRITE      R2
    // 0494: 
    // 0495:   JUMP            SAU8_DONE
    // 0496:   micro_op_end
    8'h12: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h14;  // SAU8_DONE
      CV_DATA_ALU_WR_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_OP_O = 3'h7;  // SAU
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0497: 
    // 0498: ; //////////////////////////////////////////// DAA MUL
    // 0499: ; //
    // 0500: SAU8:
    // 0501:   decode pg1_JTA SAU8 $19 ; DAA (inh)
    // 0502:   decode pg1_R1  D    $19 ; DAA (inh)
    // 0503: 
    // 0504:   decode pg1_JTA SAU8 $3D ; MUL (inh)
    // 0505:   decode pg1_R1  D    $3D ; MUL (inh)
    // 0506: 
    // 0507:   DATA_SAU_EN
    // 0508: 
    // 0509:   IF_NOT          SAU_DONE
    // 0510:   BRANCH          SAU8
    // 0511:   micro_op_end
    8'h13: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h13;  // SAU8
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_MICRO_SEQ_COND_SEL_O = 4'h3;  // SAU_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0512: 
    // 0513: SAU8_DONE:
    // 0514: 
    // 0515:   DATA_SAU_DONE
    // 0516:   DATA_WRITE      R1
    // 0517: 
    // 0518:   CCR_OP_W        OP_ooooXXXX ; SAU masks correct bits
    // 0519: 
    // 0520:   JUMP_TABLE_A_NEXT_PC
    // 0521:   micro_op_end
    8'h14: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h7;  // SAU
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
    end


    // 0522: 
    // 0523: ; //////////////////////////////////////////// SEX (in 1 micro-cycle!)
    // 0524: ; //
    // 0525: SEX:
    // 0526:   decode pg1_JTA SEX  $1D ; SEX(inh)
    // 0527:   decode pg1_R1  D    $1D ; SEX(inh)
    // 0528:   decode pg1_R2  SEXB $1D ; SEX(inh)
    // 0529: 
    // 0530:   DATA_PASS_B     R2
    // 0531:   DATA_WRITE      R1
    // 0532:   
    // 0533:   SET_DATA_WIDTH  W_R1
    // 0534: 
    // 0535:   CCR_OP_W        OP_ooooXXXo ; INFO Prog Man says V unaffected, datasheet says v=0
    // 0536: 
    // 0537:   JUMP_TABLE_A_NEXT_PC
    // 0538:   micro_op_end
    8'h15: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0539: 
    // 0540: ; //////////////////////////////////////////// CPY
    // 0541: ; //
    // 0542: CPY:
    // 0543:   decode pg2_JTA CPY $1F ; CPY (inh)
    // 0544: ; R1 = postbyte[7:0] $1F ; CPY (inh)
    // 0545: ; R2 = postbyte[3:0] $1F ; CPY (inh)
    // 0546: 
    // 0547: ; TODO INFO: could combine this state with SAU states
    // 0548: 
    // 0549:   DATA_SAU_EN ; initalize byte counter from D register
    // 0550:   micro_op_end
    8'h16: begin
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
    end


    // 0551:   
    // 0552: CPY_LOOP:
    // 0553:   DATA_SAU_EN ; enable byte counter
    // 0554: 
    // 0555:   SET_DATA_WIDTH  W_8
    // 0556: 
    // 0557:   ADDR_PASS       RR1_WR2
    // 0558:   DMEM_LOAD_W
    // 0559: 
    // 0560:   IF              SAU_DONE
    // 0561:   BRANCH          GO_NEW_PC
    // 0562:   micro_op_end
    8'h17: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h33;  // GO_NEW_PC
      CV_ADDR_ALU_REG_SEL_O = 4'h4;  // RR1_WR2
      CV_DATA_WIDTH_SEL_O = 3'h4;  // W_8
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_MICRO_SEQ_COND_SEL_O = 4'h3;  // SAU_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
    end


    // 0563:   
    // 0564:   DATA_SAU_EN ; enable byte counter
    // 0565: 
    // 0566:   SET_DATA_WIDTH  W_8
    // 0567: 
    // 0568:   DATA_PASS_B     DMEM_RD
    // 0569: 
    // 0570:   ADDR_PASS       RR1_WR2
    // 0571:   DMEM_STORE_W
    // 0572: 
    // 0573:   JUMP            CPY_LOOP
    // 0574:   micro_op_end
    8'h18: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h17;  // CPY_LOOP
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


    // 0575: 
    // 0576: 
    // 0577: 
    // 0578: ; //
    // 0579: ; ////////////////////////////////////////////////////////////////////////////
    // 0580: 
    // 0581: 
    // 0582: ; ////////////////////////////////////////////////////////////////////////////
    // 0583: ;                        LOAD TYPE INSTRUCTIONS
    // 0584: ; ////////////////////////////////////////////////////////////////////////////
    // 0585: 
    // 0586: ; //////////////////////////////////////////// ADC
    // 0587: ; //
    // 0588: ADC:
    // 0589:   decode pg1_JTA ADC     $89         ; ADCA (imm)
    // 0590:   decode pg1_R1  A       $89         ; ADCA (imm)
    // 0591:   decode pg1_R2  IDATA   $89         ; ADCA (imm)
    // 0592:                                                    
    // 0593:   decode pg1_JTA ADC     $C9         ; ADCB (imm)
    // 0594:   decode pg1_R1  B       $C9         ; ADCB (imm)
    // 0595:   decode pg1_R2  IDATA   $C9         ; ADCB (imm)
    // 0596:                                          
    // 0597:   decode pg1_JTB ADC     $99 $A9 $B9 ; ADCA (dir idx ext)
    // 0598:   decode pg1_R1  A       $99 $A9 $B9 ; ADCA (dir idx ext)
    // 0599:   decode pg1_R2  DMEM_RD $99 $A9 $B9 ; ADCA (dir idx ext)
    // 0600:                                          
    // 0601:   decode pg1_JTB ADC     $D9 $E9 $F9 ; ADCB (dir idx ext)
    // 0602:   decode pg1_R1  B       $D9 $E9 $F9 ; ADCB (dir idx ext)
    // 0603:   decode pg1_R2  DMEM_RD $D9 $E9 $F9 ; ADCB (dir idx ext)
    // 0604: 
    // 0605:   DATA_ADDC       R1, R2
    // 0606:   DATA_WRITE      R1
    // 0607: 
    // 0608:   SET_DATA_WIDTH  W_R1
    // 0609: 
    // 0610:   CCR_OP_W        OP_ooXoXXXX ; H is masked for 16bit
    // 0611: 
    // 0612:   JUMP_TABLE_A_NEXT_PC
    // 0613:   micro_op_end
    8'h19: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h4;  // OP_OOXOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h2;  // CARRY_BIT
    end


    // 0614: 
    // 0615: ; //////////////////////////////////////////// ADD
    // 0616: ; //
    // 0617: ADD:
    // 0618:   decode pg1_JTA ADD     $8B         ; ADDA (imm)
    // 0619:   decode pg1_R1  A       $8B         ; ADDA (imm)
    // 0620:   decode pg1_R2  IDATA   $8B         ; ADDA (imm)
    // 0621:                                                    
    // 0622:   decode pg1_JTA ADD     $CB         ; ADDB (imm)
    // 0623:   decode pg1_R1  B       $CB         ; ADDB (imm)
    // 0624:   decode pg1_R2  IDATA   $CB         ; ADDB (imm)
    // 0625:                                                    
    // 0626:   decode pg1_JTA ADD     $C3         ; ADDD (imm)
    // 0627:   decode pg1_R1  D       $C3         ; ADDD (imm)
    // 0628:   decode pg1_R2  IDATA   $C3         ; ADDD (imm)
    // 0629:                              
    // 0630:   decode pg1_JTB ADD     $9B $AB $BB ; ADDA (dir idx ext)
    // 0631:   decode pg1_R1  A       $9B $AB $BB ; ADDA (dir idx ext)
    // 0632:   decode pg1_R2  DMEM_RD $9B $AB $BB ; ADDA (dir idx ext)
    // 0633:                              
    // 0634:   decode pg1_JTB ADD     $DB $EB $FB ; ADDB (dir idx ext)
    // 0635:   decode pg1_R1  B       $DB $EB $FB ; ADDB (dir idx ext)
    // 0636:   decode pg1_R2  DMEM_RD $DB $EB $FB ; ADDB (dir idx ext)
    // 0637:                              
    // 0638:   decode pg1_JTB ADD     $D3 $E3 $F3 ; ADDD (dir idx ext)
    // 0639:   decode pg1_R1  D       $D3 $E3 $F3 ; ADDD (dir idx ext)
    // 0640:   decode pg1_R2  DMEM_RD $D3 $E3 $F3 ; ADDD (dir idx ext)
    // 0641: 
    // 0642:   DATA_ADD        R1, R2
    // 0643:   DATA_WRITE      R1
    // 0644: 
    // 0645:   SET_DATA_WIDTH  W_R1
    // 0646: 
    // 0647:   CCR_OP_W        OP_ooXoXXXX ; H is masked for 16bit
    // 0648: 
    // 0649:   JUMP_TABLE_A_NEXT_PC
    // 0650:   micro_op_end
    8'h1a: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h4;  // OP_OOXOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0651: 
    // 0652: 
    // 0653: ; //////////////////////////////////////////// AND
    // 0654: ; //
    // 0655: AND:
    // 0656:   decode pg1_JTA AND     $84         ; ANDA (imm)
    // 0657:   decode pg1_R1  A       $84         ; ANDA (imm)
    // 0658:   decode pg1_R2  IDATA   $84         ; ANDA (imm)
    // 0659:                                                    
    // 0660:   decode pg1_JTA AND     $C4         ; ANDB (imm)
    // 0661:   decode pg1_R1  B       $C4         ; ANDB (imm)
    // 0662:   decode pg1_R2  IDATA   $C4         ; ANDB (imm)
    // 0663:                                      
    // 0664:   decode pg1_JTB AND     $94 $A4 $B4 ; ANDA (dir idx ext)
    // 0665:   decode pg1_R1  A       $94 $A4 $B4 ; ANDA (dir idx ext)
    // 0666:   decode pg1_R2  DMEM_RD $94 $A4 $B4 ; ANDA (dir idx ext)
    // 0667:                                      
    // 0668:   decode pg1_JTB AND     $D4 $E4 $F4 ; ANDB (dir idx ext)
    // 0669:   decode pg1_R1  B       $D4 $E4 $F4 ; ANDB (dir idx ext)
    // 0670:   decode pg1_R2  DMEM_RD $D4 $E4 $F4 ; ANDB (dir idx ext)
    // 0671: 
    // 0672:   DATA_AND        R1, R2
    // 0673:   DATA_WRITE      R1
    // 0674: 
    // 0675:   SET_DATA_WIDTH  W_R1
    // 0676: 
    // 0677:   CCR_OP_W        OP_ooooXXXo 
    // 0678: 
    // 0679:   JUMP_TABLE_A_NEXT_PC
    // 0680:   micro_op_end
    8'h1b: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h4;  // A_AND_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0681: 
    // 0682: ANDCC:
    // 0683:   decode pg1_JTA ANDCC $1C ; ANDCC (imm)
    // 0684:   decode pg1_R1  CCR   $1C ; ANDCC (imm)
    // 0685:   decode pg1_R2  IDATA $1C ; ANDCC (imm)
    // 0686: 
    // 0687:   DATA_AND        R1, R2
    // 0688:   DATA_WRITE      R1
    // 0689: 
    // 0690:   SET_DATA_WIDTH  W_R1
    // 0691: 
    // 0692:   CCR_OP_W        OP_XXXXXXXX ; INFO: Never in a JTA micro-op!
    // 0693: 
    // 0694:   JUMP            GO_NEW_PC
    // 0695:   micro_op_end
    8'h1c: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h33;  // GO_NEW_PC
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


    // 0696: 
    // 0697: ; //////////////////////////////////////////// BIT
    // 0698: ; //
    // 0699: BIT:
    // 0700:   decode pg1_JTA BIT     $85         ; BITA (imm)
    // 0701:   decode pg1_R1  A       $85         ; BITA (imm)
    // 0702:   decode pg1_R2  IDATA   $85         ; BITA (imm)
    // 0703:                                                 
    // 0704:   decode pg1_JTA BIT     $C5         ; BITB (imm)
    // 0705:   decode pg1_R1  B       $C5         ; BITB (imm)
    // 0706:   decode pg1_R2  IDATA   $C5         ; BITB (imm)
    // 0707:                              
    // 0708:   decode pg1_JTB BIT     $95 $A5 $B5 ; BITA (dir idx ext)
    // 0709:   decode pg1_R1  A       $95 $A5 $B5 ; BITA (dir idx ext)
    // 0710:   decode pg1_R2  DMEM_RD $95 $A5 $B5 ; BITA (dir idx ext)
    // 0711:                              
    // 0712:   decode pg1_JTB BIT     $D5 $E5 $F5 ; BITB (dir idx ext)
    // 0713:   decode pg1_R1  B       $D5 $E5 $F5 ; BITB (dir idx ext)
    // 0714:   decode pg1_R2  DMEM_RD $D5 $E5 $F5 ; BITB (dir idx ext)
    // 0715: 
    // 0716:   DATA_AND        R1, R2
    // 0717: 
    // 0718:   SET_DATA_WIDTH  W_R1
    // 0719: 
    // 0720:   CCR_OP_W        OP_ooooXXXo 
    // 0721: 
    // 0722:   JUMP_TABLE_A_NEXT_PC
    // 0723:   micro_op_end
    8'h1d: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_OP_O = 3'h4;  // A_AND_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0724: 
    // 0725: ; //////////////////////////////////////////// CMP
    // 0726: ; //
    // 0727: CMP:
    // 0728:   decode pg1_JTA CMP     $81         ; CMPA (imm)
    // 0729:   decode pg1_R1  A       $81         ; CMPA (imm)
    // 0730:   decode pg1_R2  IDATA   $81         ; CMPA (imm)
    // 0731:                                                
    // 0732:   decode pg1_JTA CMP     $C1         ; CMPB (imm)
    // 0733:   decode pg1_R1  B       $C1         ; CMPB (imm)
    // 0734:   decode pg1_R2  IDATA   $C1         ; CMPB (imm)
    // 0735:                                                
    // 0736:   decode pg2_JTA CMP     $83         ; CMPD (imm)
    // 0737:   decode pg2_R1  D       $83         ; CMPD (imm)
    // 0738:   decode pg2_R2  IDATA   $83         ; CMPD (imm)
    // 0739:                                                
    // 0740:   decode pg3_JTA CMP     $8C         ; CMPS (imm)
    // 0741:   decode pg3_R1  S       $8C         ; CMPS (imm)
    // 0742:   decode pg3_R2  IDATA   $8C         ; CMPS (imm)
    // 0743:                                                
    // 0744:   decode pg3_JTA CMP     $83         ; CMPU (imm)
    // 0745:   decode pg3_R1  U       $83         ; CMPU (imm)
    // 0746:   decode pg3_R2  IDATA   $83         ; CMPU (imm)
    // 0747:                                                
    // 0748:   decode pg1_JTA CMP     $8C         ; CMPX (imm)
    // 0749:   decode pg1_R1  X       $8C         ; CMPX (imm)
    // 0750:   decode pg1_R2  IDATA   $8C         ; CMPX (imm)
    // 0751:                                                
    // 0752:   decode pg2_JTA CMP     $8C         ; CMPY (imm)
    // 0753:   decode pg2_R1  Y       $8C         ; CMPY (imm)
    // 0754:   decode pg2_R2  IDATA   $8C         ; CMPY (imm)
    // 0755:                              
    // 0756:   decode pg1_JTB CMP     $91 $A1 $B1 ; CMPA (dir idx ext)
    // 0757:   decode pg1_R1  A       $91 $A1 $B1 ; CMPA (dir idx ext)
    // 0758:   decode pg1_R2  DMEM_RD $91 $A1 $B1 ; CMPA (dir idx ext)
    // 0759:                              
    // 0760:   decode pg1_JTB CMP     $D1 $E1 $F1 ; CMPB (dir idx ext)
    // 0761:   decode pg1_R1  B       $D1 $E1 $F1 ; CMPB (dir idx ext)
    // 0762:   decode pg1_R2  DMEM_RD $D1 $E1 $F1 ; CMPB (dir idx ext)
    // 0763:                              
    // 0764:   decode pg2_JTB CMP     $93 $A3 $B3 ; CMPD (dir idx ext)
    // 0765:   decode pg2_R1  D       $93 $A3 $B3 ; CMPD (dir idx ext)
    // 0766:   decode pg2_R2  DMEM_RD $93 $A3 $B3 ; CMPD (dir idx ext)
    // 0767:                              
    // 0768:   decode pg3_JTB CMP     $9C $AC $BC ; CMPS (dir idx ext)
    // 0769:   decode pg3_R1  S       $9C $AC $BC ; CMPS (dir idx ext)
    // 0770:   decode pg3_R2  DMEM_RD $9C $AC $BC ; CMPS (dir idx ext)
    // 0771:                              
    // 0772:   decode pg3_JTB CMP     $93 $A3 $B3 ; CMPU (dir idx ext)
    // 0773:   decode pg3_R1  U       $93 $A3 $B3 ; CMPU (dir idx ext)
    // 0774:   decode pg3_R2  DMEM_RD $93 $A3 $B3 ; CMPU (dir idx ext)
    // 0775:                              
    // 0776:   decode pg1_JTB CMP     $9C $AC $BC ; CMPX (dir idx ext)
    // 0777:   decode pg1_R1  X       $9C $AC $BC ; CMPX (dir idx ext)
    // 0778:   decode pg1_R2  DMEM_RD $9C $AC $BC ; CMPX (dir idx ext)
    // 0779:                              
    // 0780:   decode pg2_JTB CMP     $9C $AC $BC ; CMPY (dir idx ext)
    // 0781:   decode pg2_R1  Y       $9C $AC $BC ; CMPY (dir idx ext)
    // 0782:   decode pg2_R2  DMEM_RD $9C $AC $BC ; CMPY (dir idx ext)
    // 0783: 
    // 0784:   DATA_SUB        R1, R2
    // 0785: 
    // 0786:   SET_DATA_WIDTH  W_R1
    // 0787: 
    // 0788:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 0789: 
    // 0790:   JUMP_TABLE_A_NEXT_PC
    // 0791:   micro_op_end
    8'h1e: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0792: 
    // 0793: 
    // 0794: ; //////////////////////////////////////////// CWAI
    // 0795: ; //
    // 0796: CWAI:
    // 0797:   decode pg1_JTA CWAI           $3C ; CWAI (imm)
    // 0798:   decode pg1_JTB INTERRUPT_CWAI $3C ; CWAI (imm)
    // 0799:   decode pg1_AR  S              $3C ; CWAI (imm)
    // 0800:   decode pg1_R1  PC             $3C ; CWAI (imm)
    // 0801:   decode pg1_R2  CCR            $3C ; CWAI (imm)
    // 0802: 
    // 0803:   DATA_AND        R2, IDATA ; CC AND #imm
    // 0804:   DATA_WRITE      R2
    // 0805: 
    // 0806:   SET_DATA_WIDTH  W_8
    // 0807: 
    // 0808:   CCR_OP_W        OP_XXXXXXXX
    // 0809: 
    // 0810:   JUMP            INTERRUPT ; E = 1, push all, then JTB = INTERRUPT_CWAI
    // 0811:   micro_op_end
    8'h1f: begin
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


    // 0812: 
    // 0813: 
    // 0814: ; //////////////////////////////////////////// EOR
    // 0815: ; //
    // 0816: EOR:
    // 0817:   decode pg1_JTA EOR     $88         ; EORA (imm)
    // 0818:   decode pg1_R1  A       $88         ; EORA (imm)
    // 0819:   decode pg1_R2  IDATA   $88         ; EORA (imm)
    // 0820:                                                 
    // 0821:   decode pg1_JTA EOR     $C8         ; EORB (imm)
    // 0822:   decode pg1_R1  B       $C8         ; EORB (imm)
    // 0823:   decode pg1_R2  IDATA   $C8         ; EORB (imm)
    // 0824:                              
    // 0825:   decode pg1_JTB EOR     $98 $A8 $B8 ; EORA (dir idx ext)
    // 0826:   decode pg1_R1  A       $98 $A8 $B8 ; EORA (dir idx ext)
    // 0827:   decode pg1_R2  DMEM_RD $98 $A8 $B8 ; EORA (dir idx ext)
    // 0828:                              
    // 0829:   decode pg1_JTB EOR     $D8 $E8 $F8 ; EORB (dir idx ext)
    // 0830:   decode pg1_R1  B       $D8 $E8 $F8 ; EORB (dir idx ext)
    // 0831:   decode pg1_R2  DMEM_RD $D8 $E8 $F8 ; EORB (dir idx ext)
    // 0832: 
    // 0833:   DATA_XOR        R1, R2
    // 0834:   DATA_WRITE      R1
    // 0835: 
    // 0836:   SET_DATA_WIDTH  W_R1
    // 0837: 
    // 0838:   CCR_OP_W        OP_ooooXXXo 
    // 0839: 
    // 0840:   JUMP_TABLE_A_NEXT_PC
    // 0841:   micro_op_end
    8'h20: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h6;  // A_XOR_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0842: 
    // 0843: ; //////////////////////////////////////////// LD
    // 0844: ; //
    // 0845: LD:
    // 0846:   decode pg1_JTA LD      $86         ; LDA (imm)
    // 0847:   decode pg1_R1  A       $86         ; LDA (imm)
    // 0848:   decode pg1_R2  IDATA   $86         ; LDA (imm)
    // 0849:                                                 
    // 0850:   decode pg1_JTA LD      $C6         ; LDB (imm)
    // 0851:   decode pg1_R1  B       $C6         ; LDB (imm)
    // 0852:   decode pg1_R2  IDATA   $C6         ; LDB (imm)
    // 0853:                                                 
    // 0854:   decode pg1_JTA LD      $CC         ; LDD (imm)
    // 0855:   decode pg1_R1  D       $CC         ; LDD (imm)
    // 0856:   decode pg1_R2  IDATA   $CC         ; LDD (imm)
    // 0857:                                                 
    // 0858:   decode pg2_JTA LD      $CE         ; LDS (imm)
    // 0859:   decode pg2_R1  S       $CE         ; LDS (imm)
    // 0860:   decode pg2_R2  IDATA   $CE         ; LDS (imm)
    // 0861:                                                 
    // 0862:   decode pg1_JTA LD      $CE         ; LDU (imm)
    // 0863:   decode pg1_R1  U       $CE         ; LDU (imm)
    // 0864:   decode pg1_R2  IDATA   $CE         ; LDU (imm)
    // 0865:                                                 
    // 0866:   decode pg1_JTA LD      $8E         ; LDX (imm)
    // 0867:   decode pg1_R1  X       $8E         ; LDX (imm)
    // 0868:   decode pg1_R2  IDATA   $8E         ; LDX (imm)
    // 0869:                                                 
    // 0870:   decode pg2_JTA LD      $8E         ; LDY (imm)
    // 0871:   decode pg2_R1  Y       $8E         ; LDY (imm)
    // 0872:   decode pg2_R2  IDATA   $8E         ; LDY (imm)
    // 0873:                              
    // 0874:   decode pg1_JTB LD      $96 $A6 $B6 ; LDA (dir idx ext)
    // 0875:   decode pg1_R1  A       $96 $A6 $B6 ; LDA (dir idx ext)
    // 0876:   decode pg1_R2  DMEM_RD $96 $A6 $B6 ; LDA (dir idx ext)
    // 0877:                              
    // 0878:   decode pg1_JTB LD      $D6 $E6 $F6 ; LDB (dir idx ext)
    // 0879:   decode pg1_R1  B       $D6 $E6 $F6 ; LDB (dir idx ext)
    // 0880:   decode pg1_R2  DMEM_RD $D6 $E6 $F6 ; LDB (dir idx ext)
    // 0881:                              
    // 0882:   decode pg1_JTB LD      $DC $EC $FC ; LDD (dir idx ext)
    // 0883:   decode pg1_R1  D       $DC $EC $FC ; LDD (dir idx ext)
    // 0884:   decode pg1_R2  DMEM_RD $DC $EC $FC ; LDD (dir idx ext)
    // 0885:                              
    // 0886:   decode pg2_JTB LD      $DE $EE $FE ; LDS (dir idx ext)
    // 0887:   decode pg2_R1  S       $DE $EE $FE ; LDS (dir idx ext)
    // 0888:   decode pg2_R2  DMEM_RD $DE $EE $FE ; LDS (dir idx ext)
    // 0889:                              
    // 0890:   decode pg1_JTB LD      $DE $EE $FE ; LDU (dir idx ext)
    // 0891:   decode pg1_R1  U       $DE $EE $FE ; LDU (dir idx ext)
    // 0892:   decode pg1_R2  DMEM_RD $DE $EE $FE ; LDU (dir idx ext)
    // 0893:                              
    // 0894:   decode pg1_JTB LD      $9E $AE $BE ; LDX (dir idx ext)
    // 0895:   decode pg1_R1  X       $9E $AE $BE ; LDX (dir idx ext)
    // 0896:   decode pg1_R2  DMEM_RD $9E $AE $BE ; LDX (dir idx ext)
    // 0897:                              
    // 0898:   decode pg2_JTB LD      $9E $AE $BE ; LDY (dir idx ext)
    // 0899:   decode pg2_R1  Y       $9E $AE $BE ; LDY (dir idx ext)
    // 0900:   decode pg2_R2  DMEM_RD $9E $AE $BE ; LDY (dir idx ext)
    // 0901: 
    // 0902:   DATA_PASS_B     R2
    // 0903:   DATA_WRITE      R1
    // 0904: 
    // 0905:   SET_DATA_WIDTH  W_R1
    // 0906: 
    // 0907:   CCR_OP_W        OP_ooooXXXo
    // 0908: 
    // 0909:   JUMP_TABLE_A_NEXT_PC
    // 0910:   micro_op_end
    8'h21: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0911: 
    // 0912: ; //////////////////////////////////////////// OR
    // 0913: ; //
    // 0914: OR:
    // 0915:   decode pg1_JTA OR      $8A         ; ORA (imm)
    // 0916:   decode pg1_R1  A       $8A         ; ORA (imm)
    // 0917:   decode pg1_R2  IDATA   $8A         ; ORA (imm)
    // 0918:                                                 
    // 0919:   decode pg1_JTA OR      $CA         ; ORB (imm)
    // 0920:   decode pg1_R1  B       $CA         ; ORB (imm)
    // 0921:   decode pg1_R2  IDATA   $CA         ; ORB (imm)
    // 0922:                              
    // 0923:   decode pg1_JTB OR      $9A $AA $BA ; ORA (dir idx ext)
    // 0924:   decode pg1_R1  A       $9A $AA $BA ; ORA (dir idx ext)
    // 0925:   decode pg1_R2  DMEM_RD $9A $AA $BA ; ORA (dir idx ext)
    // 0926:                              
    // 0927:   decode pg1_JTB OR      $DA $EA $FA ; ORB (dir idx ext)
    // 0928:   decode pg1_R1  B       $DA $EA $FA ; ORB (dir idx ext)
    // 0929:   decode pg1_R2  DMEM_RD $DA $EA $FA ; ORB (dir idx ext)
    // 0930: 
    // 0931:   DATA_OR         R1, R2
    // 0932:   DATA_WRITE      R1
    // 0933: 
    // 0934:   SET_DATA_WIDTH  W_R1
    // 0935: 
    // 0936:   CCR_OP_W        OP_ooooXXXo 
    // 0937: 
    // 0938:   JUMP_TABLE_A_NEXT_PC
    // 0939:   micro_op_end
    8'h22: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h5;  // A_OR_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0940: 
    // 0941: ORCC:
    // 0942:   decode pg1_JTA ORCC  $1A ; ORCC (imm)
    // 0943:   decode pg1_R1  CCR   $1A ; ORCC (imm)
    // 0944:   decode pg1_R2  IDATA $1A ; ORCC (imm)
    // 0945: 
    // 0946:   DATA_OR         R1, R2   
    // 0947:   DATA_WRITE      R1
    // 0948: 
    // 0949:   SET_DATA_WIDTH  W_R1
    // 0950: 
    // 0951:   CCR_OP_W        OP_XXXXXXXX ; INFO: Never in a JTA micro-op!
    // 0952: 
    // 0953:   JUMP            GO_NEW_PC
    // 0954:   micro_op_end
    8'h23: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h33;  // GO_NEW_PC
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


    // 0955: 
    // 0956: ; //////////////////////////////////////////// SBC
    // 0957: ; //
    // 0958: SBC:
    // 0959:   decode pg1_JTA SBC     $82         ; SBCA (imm)
    // 0960:   decode pg1_R1  A       $82         ; SBCA (imm)
    // 0961:   decode pg1_R2  IDATA   $82         ; SBCA (imm)
    // 0962:                                                 
    // 0963:   decode pg1_JTA SBC     $C2         ; SBCB (imm)
    // 0964:   decode pg1_R1  B       $C2         ; SBCB (imm)
    // 0965:   decode pg1_R2  IDATA   $C2         ; SBCB (imm)
    // 0966:                              
    // 0967:   decode pg1_JTB SBC     $92 $A2 $B2 ; SBCA (dir idx ext)
    // 0968:   decode pg1_R1  A       $92 $A2 $B2 ; SBCA (dir idx ext)
    // 0969:   decode pg1_R2  DMEM_RD $92 $A2 $B2 ; SBCA (dir idx ext)
    // 0970:                                                      
    // 0971:   decode pg1_JTB SBC     $D2 $E2 $F2 ; SBCB (dir idx ext)
    // 0972:   decode pg1_R1  B       $D2 $E2 $F2 ; SBCB (dir idx ext)
    // 0973:   decode pg1_R2  DMEM_RD $D2 $E2 $F2 ; SBCB (dir idx ext)
    // 0974: 
    // 0975:   DATA_SUBC       R1, R2
    // 0976:   DATA_WRITE      R1
    // 0977: 
    // 0978:   SET_DATA_WIDTH  W_R1
    // 0979: 
    // 0980:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 0981: 
    // 0982:   JUMP_TABLE_A_NEXT_PC
    // 0983:   micro_op_end
    8'h24: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h2;  // CARRY_BIT
    end


    // 0984: 
    // 0985: ; //////////////////////////////////////////// SUB
    // 0986: ; //
    // 0987: SUB:
    // 0988:   decode pg1_JTA SUB     $80         ; SUBA (imm)
    // 0989:   decode pg1_R1  A       $80         ; SUBA (imm)
    // 0990:   decode pg1_R2  IDATA   $80         ; SUBA (imm)
    // 0991:                                                 
    // 0992:   decode pg1_JTA SUB     $C0         ; SUBB (imm)
    // 0993:   decode pg1_R1  B       $C0         ; SUBB (imm)
    // 0994:   decode pg1_R2  IDATA   $C0         ; SUBB (imm)
    // 0995:                                                 
    // 0996:   decode pg1_JTA SUB     $83         ; SUBD (imm)
    // 0997:   decode pg1_R1  D       $83         ; SUBD (imm)
    // 0998:   decode pg1_R2  IDATA   $83         ; SUBD (imm)
    // 0999:                              
    // 1000:   decode pg1_JTB SUB     $90 $A0 $B0 ; SUBA (dir idx ext)
    // 1001:   decode pg1_R1  A       $90 $A0 $B0 ; SUBA (dir idx ext)
    // 1002:   decode pg1_R2  DMEM_RD $90 $A0 $B0 ; SUBA (dir idx ext)
    // 1003:                                                       
    // 1004:   decode pg1_JTB SUB     $D0 $E0 $F0 ; SUBB (dir idx ext)
    // 1005:   decode pg1_R1  B       $D0 $E0 $F0 ; SUBB (dir idx ext)
    // 1006:   decode pg1_R2  DMEM_RD $D0 $E0 $F0 ; SUBB (dir idx ext)
    // 1007:                                                       
    // 1008:   decode pg1_JTB SUB     $93 $A3 $B3 ; SUBD (dir idx ext)
    // 1009:   decode pg1_R1  D       $93 $A3 $B3 ; SUBD (dir idx ext)
    // 1010:   decode pg1_R2  DMEM_RD $93 $A3 $B3 ; SUBD (dir idx ext)
    // 1011: 
    // 1012:   DATA_SUB        R1, R2
    // 1013:   DATA_WRITE      R1
    // 1014: 
    // 1015:   SET_DATA_WIDTH  W_R1
    // 1016: 
    // 1017:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected (8-bit)
    // 1018: 
    // 1019:   JUMP_TABLE_A_NEXT_PC
    // 1020:   micro_op_end
    8'h25: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 1021: 
    // 1022: 
    // 1023: ; //
    // 1024: ; ////////////////////////////////////////////////////////////////////////////
    // 1025: 
    // 1026: 
    // 1027: ; ////////////////////////////////////////////////////////////////////////////
    // 1028: ;                        STORE INSTRUCTIONS
    // 1029: ; ////////////////////////////////////////////////////////////////////////////
    // 1030: ; //
    // 1031: 
    // 1032: ; //////////////////////////////////////////// ST
    // 1033: ; //
    // 1034: ST:
    // 1035:   decode pg1_JTA ST    $97 $B7 ; STA (dir ext)
    // 1036:   decode pg1_R1  A     $97 $B7 ; STA (dir ext)
    // 1037:   decode pg1_AR  IDATA $97 $B7 ; STA (dir ext)
    // 1038:                            
    // 1039:   decode pg1_JTA ST    $D7 $F7 ; STB (dir ext)
    // 1040:   decode pg1_R1  B     $D7 $F7 ; STB (dir ext)
    // 1041:   decode pg1_AR  IDATA $D7 $F7 ; STB (dir ext)
    // 1042:                            
    // 1043:   decode pg1_JTA ST    $DD $FD ; STD (dir ext)
    // 1044:   decode pg1_R1  D     $DD $FD ; STD (dir ext)
    // 1045:   decode pg1_AR  IDATA $DD $FD ; STD (dir ext)
    // 1046:                            
    // 1047:   decode pg2_JTA ST    $DF $FF ; STS (dir ext)
    // 1048:   decode pg2_R1  S     $DF $FF ; STS (dir ext)
    // 1049:   decode pg2_AR  IDATA $DF $FF ; STS (dir ext)
    // 1050:                            
    // 1051:   decode pg1_JTA ST    $DF $FF ; STU (dir ext)
    // 1052:   decode pg1_R1  U     $DF $FF ; STU (dir ext)
    // 1053:   decode pg1_AR  IDATA $DF $FF ; STU (dir ext)
    // 1054:                            
    // 1055:   decode pg1_JTA ST    $9F $BF ; STX (dir ext)
    // 1056:   decode pg1_R1  X     $9F $BF ; STX (dir ext)
    // 1057:   decode pg1_AR  IDATA $9F $BF ; STX (dir ext)
    // 1058:                            
    // 1059:   decode pg2_JTA ST    $9F $BF ; STY (dir ext)
    // 1060:   decode pg2_R1  Y     $9F $BF ; STY (dir ext)
    // 1061:   decode pg2_AR  IDATA $9F $BF ; STY (dir ext)
    // 1062:                            
    // 1063:   decode pg1_JTB ST    $A7     ; STA (idx)
    // 1064:   decode pg1_R1  A     $A7     ; STA (idx)
    // 1065:   decode pg1_AR  EA    $A7     ; STA (idx)
    // 1066:                                    
    // 1067:   decode pg1_JTB ST    $E7     ; STB (idx)
    // 1068:   decode pg1_R1  B     $E7     ; STB (idx)
    // 1069:   decode pg1_AR  EA    $E7     ; STB (idx)
    // 1070:                                    
    // 1071:   decode pg1_JTB ST    $ED     ; STD (idx)
    // 1072:   decode pg1_R1  D     $ED     ; STD (idx)
    // 1073:   decode pg1_AR  EA    $ED     ; STD (idx)
    // 1074:                                    
    // 1075:   decode pg2_JTB ST    $EF     ; STS (idx)
    // 1076:   decode pg2_R1  S     $EF     ; STS (idx)
    // 1077:   decode pg2_AR  EA    $EF     ; STS (idx)
    // 1078:                                    
    // 1079:   decode pg1_JTB ST    $EF     ; STU (idx)
    // 1080:   decode pg1_R1  U     $EF     ; STU (idx)
    // 1081:   decode pg1_AR  EA    $EF     ; STU (idx)
    // 1082:                                    
    // 1083:   decode pg1_JTB ST    $AF     ; STX (idx)
    // 1084:   decode pg1_R1  X     $AF     ; STX (idx)
    // 1085:   decode pg1_AR  EA    $AF     ; STX (idx)
    // 1086:                                    
    // 1087:   decode pg2_JTB ST    $AF     ; STY (idx)
    // 1088:   decode pg2_R1  Y     $AF     ; STY (idx)
    // 1089:   decode pg2_AR  EA    $AF     ; STY (idx)
    // 1090: 
    // 1091:   DATA_PASS_A     R1
    // 1092: 
    // 1093:   SET_DATA_WIDTH  W_R1
    // 1094: 
    // 1095:   CCR_OP_W        OP_ooooXXXo
    // 1096: 
    // 1097:   ADDR_PASS       AR
    // 1098:   DMEM_STORE_W
    // 1099: 
    // 1100:   JUMP_TABLE_A_NEXT_PC
    // 1101:   micro_op_end
    8'h26: begin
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


    // 1102: 
    // 1103: ; //
    // 1104: ; ////////////////////////////////////////////////////////////////////////////
    // 1105: 
    // 1106: 
    // 1107: ; ////////////////////////////////////////////////////////////////////////////
    // 1108: ;                   MODIFY MEMORY OR ACCUMULATOR INSTRUCTIONS
    // 1109: ; ////////////////////////////////////////////////////////////////////////////
    // 1110: ; //
    // 1111: 
    // 1112: ; //////////////////////////////////////////// ASL LSL
    // 1113: ; //
    // 1114: ASL_LSL:
    // 1115:   decode pg1_JTA ASL_LSL $48         ; ASLA LSLA (inh)
    // 1116:   decode pg1_R1  A       $48         ; ASLA LSLA (inh)
    // 1117:                                         
    // 1118:   decode pg1_JTA ASL_LSL $58         ; ASLB LSLB (inh)
    // 1119:   decode pg1_R1  B       $58         ; ASLB LSLB (inh)
    // 1120:                              
    // 1121:   decode pg1_JTB ASL_LSL $08 $68 $78 ; ASL LSL (dir idx ext)
    // 1122:   decode pg1_R1  DMEM_RD $08 $68 $78 ; ASL LSL (dir idx ext)
    // 1123: 
    // 1124:   DATA_LSHIFT_W   R1, ZERO_BIT
    // 1125:   DATA_WRITE      R1
    // 1126: 
    // 1127:   SET_DATA_WIDTH  W_R1
    // 1128: 
    // 1129:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 1130: 
    // 1131:   ADDR_PASS       EA
    // 1132:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1133: 
    // 1134:   JUMP_TABLE_A_NEXT_PC
    // 1135:   micro_op_end
    8'h27: begin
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


    // 1136: 
    // 1137: ; //////////////////////////////////////////// ASR
    // 1138: ; //
    // 1139: ASR:
    // 1140:   decode pg1_JTA ASR     $47         ; ASRA (inh)
    // 1141:   decode pg1_R1  A       $47         ; ASRA (inh)
    // 1142:                                          
    // 1143:   decode pg1_JTA ASR     $57         ; ASRB (inh)
    // 1144:   decode pg1_R1  B       $57         ; ASRB (inh)
    // 1145:                              
    // 1146:   decode pg1_JTB ASR     $07 $67 $77 ; ASR (dir idx ext)
    // 1147:   decode pg1_R1  DMEM_RD $07 $67 $77 ; ASR (dir idx ext)
    // 1148: 
    // 1149:   DATA_RSHIFT_W   SIGN_BIT, R1
    // 1150:   DATA_WRITE      R1
    // 1151: 
    // 1152:   SET_DATA_WIDTH  W_R1
    // 1153: 
    // 1154:   CCR_OP_W        OP_ooooXXoX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 1155: 
    // 1156:   ADDR_PASS       EA
    // 1157:   DMEM_STORE_W  ; Disabled for inherent addressing modes
    // 1158: 
    // 1159:   JUMP_TABLE_A_NEXT_PC
    // 1160:   micro_op_end
    8'h28: begin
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


    // 1161: 
    // 1162: ; //////////////////////////////////////////// CLR
    // 1163: ; //
    // 1164: ; // This is a little different than other memory modify
    // 1165: ; // instructions. It does not load the memory first like
    // 1166: ; // the 6809. It just writes a zero to be more efficient
    // 1167: CLR:
    // 1168: 
    // 1169:   decode pg1_JTA CLR     $4F     ; CLRA (inh)
    // 1170:   decode pg1_R1  A       $4F     ; CLRA (inh)
    // 1171:                                      
    // 1172:   decode pg1_JTA CLR     $5F     ; CLRB (inh)
    // 1173:   decode pg1_R1  B       $5F     ; CLRB (inh)
    // 1174:                            
    // 1175:   decode pg1_JTA CLR     $0F $7F ; CLR (dir ext)
    // 1176:   decode pg1_R1  DMEM_RD $0F $7F ; CLR (dir ext) sets 8bit width
    // 1177:   decode pg1_AR  IDATA   $0F $7F ; CLR (dir ext)
    // 1178:                            
    // 1179:   decode pg1_JTB CLR     $6F     ; CLR (idx)
    // 1180:   decode pg1_R1  DMEM_RD $6F     ; CLR (idx) sets 8bit width
    // 1181:   decode pg1_AR  EA      $6F     ; CLR (idx)
    // 1182: 
    // 1183:   DATA_PASS_B     ZERO 
    // 1184:   DATA_WRITE      R1
    // 1185: 
    // 1186:   SET_DATA_WIDTH  W_R1
    // 1187: 
    // 1188:   CCR_OP_W        OP_ooooXXXX
    // 1189: 
    // 1190:   ADDR_PASS       AR
    // 1191:   DMEM_STORE_W  ; Disabled for inherent addressing modes
    // 1192: 
    // 1193:   JUMP_TABLE_A_NEXT_PC
    // 1194:   micro_op_end
    8'h29: begin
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


    // 1195: 
    // 1196: ; //////////////////////////////////////////// COM
    // 1197: ; //
    // 1198: COM:
    // 1199:   decode pg1_JTA COM     $43         ; COMA (inh)
    // 1200:   decode pg1_R1  A       $43         ; COMA (inh)
    // 1201:   decode pg1_R2  A       $43         ; COMA (inh)
    // 1202:                                          
    // 1203:   decode pg1_JTA COM     $53         ; COMB (inh)
    // 1204:   decode pg1_R1  B       $53         ; COMB (inh)
    // 1205:   decode pg1_R2  B       $53         ; COMB (inh)
    // 1206:                              
    // 1207:   decode pg1_JTB COM     $03 $63 $73 ; COM (dir idx ext)
    // 1208:   decode pg1_R1  DMEM_RD $03 $63 $73 ; COM (dir idx ext) sets 8bit width
    // 1209:   decode pg1_R2  DMEM_RD $03 $63 $73 ; COM (dir idx ext)
    // 1210: 
    // 1211:   DATA_INVERT_B   R2
    // 1212:   DATA_WRITE      R1
    // 1213: 
    // 1214:   SET_DATA_WIDTH  W_R1
    // 1215: 
    // 1216:   CCR_OP_W        OP_ooooXXXX ; INFO Carry should be set to 1 for 6800 compatibility
    // 1217: 
    // 1218:   ADDR_PASS       EA
    // 1219:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1220: 
    // 1221:   JUMP_TABLE_A_NEXT_PC
    // 1222:   micro_op_end
    8'h2a: begin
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


    // 1223: 
    // 1224: ; //////////////////////////////////////////// DEC
    // 1225: ; //
    // 1226: DEC:
    // 1227:   decode pg1_JTA DEC     $4A         ; DECA (inh)
    // 1228:   decode pg1_R1  A       $4A         ; DECA (inh)
    // 1229:                                          
    // 1230:   decode pg1_JTA DEC     $5A         ; DECB (inh)
    // 1231:   decode pg1_R1  B       $5A         ; DECB (inh)
    // 1232:                              
    // 1233:   decode pg1_JTB DEC     $0A $6A $7A ; DEC (dir idx ext)
    // 1234:   decode pg1_R1  DMEM_RD $0A $6A $7A ; DEC (dir idx ext)
    // 1235: 
    // 1236:   DATA_DEC        R1
    // 1237:   DATA_WRITE      R1
    // 1238: 
    // 1239:   SET_DATA_WIDTH  W_R1
    // 1240:   
    // 1241:   CCR_OP_W        OP_ooooXXXo
    // 1242: 
    // 1243:   ADDR_PASS       EA
    // 1244:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1245: 
    // 1246:   JUMP_TABLE_A_NEXT_PC
    // 1247:   micro_op_end
    8'h2b: begin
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


    // 1248: 
    // 1249: ; //////////////////////////////////////////// INC
    // 1250: ; //
    // 1251: INC:
    // 1252:   decode pg1_JTA INC     $4C         ; INCA (inh)
    // 1253:   decode pg1_R1  A       $4C         ; INCA (inh)
    // 1254:                                          
    // 1255:   decode pg1_JTA INC     $5C         ; INCB (inh)
    // 1256:   decode pg1_R1  B       $5C         ; INCB (inh)
    // 1257:                              
    // 1258:   decode pg1_JTB INC     $0C $6C $7C ; INC (dir idx ext)
    // 1259:   decode pg1_R1  DMEM_RD $0C $6C $7C ; INC (dir idx ext)
    // 1260: 
    // 1261:   DATA_INC        R1
    // 1262:   DATA_WRITE      R1
    // 1263: 
    // 1264:   SET_DATA_WIDTH  W_R1
    // 1265: 
    // 1266:   CCR_OP_W        OP_ooooXXXo
    // 1267: 
    // 1268:   ADDR_PASS       EA
    // 1269:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1270: 
    // 1271:   JUMP_TABLE_A_NEXT_PC
    // 1272:   micro_op_end
    8'h2c: begin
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


    // 1273: 
    // 1274: ; //////////////////////////////////////////// LSR
    // 1275: ; //
    // 1276: LSR:
    // 1277:   decode pg1_JTA LSR     $44         ; LSRA (inh)
    // 1278:   decode pg1_R1  A       $44         ; LSRA (inh)
    // 1279:                                          
    // 1280:   decode pg1_JTA LSR     $54         ; LSRB (inh)
    // 1281:   decode pg1_R1  B       $54         ; LSRB (inh)
    // 1282:                              
    // 1283:   decode pg1_JTB LSR     $04 $64 $74 ; LSR (dir idx ext)
    // 1284:   decode pg1_R1  DMEM_RD $04 $64 $74 ; LSR (dir idx ext)
    // 1285: 
    // 1286:   DATA_RSHIFT_W   ZERO_BIT, R1
    // 1287:   DATA_WRITE      R1
    // 1288: 
    // 1289:   SET_DATA_WIDTH  W_R1
    // 1290: 
    // 1291:   CCR_OP_W        OP_ooooXXoX
    // 1292: 
    // 1293:   ADDR_PASS       EA
    // 1294:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1295: 
    // 1296:   JUMP_TABLE_A_NEXT_PC
    // 1297:   micro_op_end
    8'h2d: begin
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


    // 1298: 
    // 1299: ; //////////////////////////////////////////// NEG
    // 1300: ; //
    // 1301: NEG:
    // 1302:   decode pg1_JTA NEG     $40         ; NEGA (inh)
    // 1303:   decode pg1_R1  A       $40         ; NEGA (inh)
    // 1304:   decode pg1_R2  A       $40         ; NEGA (inh)
    // 1305:                                          
    // 1306:   decode pg1_JTA NEG     $50         ; NEGB (inh)
    // 1307:   decode pg1_R1  B       $50         ; NEGB (inh)
    // 1308:   decode pg1_R2  B       $50         ; NEGB (inh)
    // 1309:                                          
    // 1310:   decode pg1_JTB NEG     $00 $60 $70 ; NEG (dir idx ext)
    // 1311:   decode pg1_R1  DMEM_RD $00 $60 $70 ; NEG (dir idx ext) sets 8bit width
    // 1312:   decode pg1_R2  DMEM_RD $00 $60 $70 ; NEG (dir idx ext)
    // 1313: 
    // 1314:   DATA_SUB        ZERO, R2
    // 1315:   DATA_WRITE      R1
    // 1316: 
    // 1317:   SET_DATA_WIDTH  W_R1
    // 1318: 
    // 1319:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 1320: 
    // 1321:   ADDR_PASS       EA
    // 1322:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1323: 
    // 1324:   JUMP_TABLE_A_NEXT_PC
    // 1325:   micro_op_end
    8'h2e: begin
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


    // 1326: 
    // 1327: ; //////////////////////////////////////////// ROL
    // 1328: ; //
    // 1329: ROL:
    // 1330:   decode pg1_JTA ROL     $49         ; ROLA (inh)
    // 1331:   decode pg1_R1  A       $49         ; ROLA (inh)
    // 1332:                                          
    // 1333:   decode pg1_JTA ROL     $59         ; ROLB (inh)
    // 1334:   decode pg1_R1  B       $59         ; ROLB (inh)
    // 1335:                                          
    // 1336:   decode pg1_JTB ROL     $09 $69 $79 ; ROL (dir idx ext)
    // 1337:   decode pg1_R1  DMEM_RD $09 $69 $79 ; ROL (dir idx ext)
    // 1338: 
    // 1339:   DATA_LSHIFT_W   R1, CARRY_BIT
    // 1340:   DATA_WRITE      R1
    // 1341: 
    // 1342:   SET_DATA_WIDTH  W_R1
    // 1343: 
    // 1344:   CCR_OP_W        OP_ooooXXXX
    // 1345: 
    // 1346:   ADDR_PASS       EA
    // 1347:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1348: 
    // 1349:   JUMP_TABLE_A_NEXT_PC
    // 1350:   micro_op_end
    8'h2f: begin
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


    // 1351: 
    // 1352: ; //////////////////////////////////////////// ROR
    // 1353: ; //
    // 1354: ROR:
    // 1355:   decode pg1_JTA ROR     $46         ; RORA (inh)
    // 1356:   decode pg1_R1  A       $46         ; RORA (inh)
    // 1357:                                                    
    // 1358:   decode pg1_JTA ROR     $56         ; RORB (inh)
    // 1359:   decode pg1_R1  B       $56         ; RORB (inh)
    // 1360:                              
    // 1361:   decode pg1_JTB ROR     $06 $66 $76 ; ROR (dir idx ext)
    // 1362:   decode pg1_R1  DMEM_RD $06 $66 $76 ; ROR (dir idx ext)
    // 1363: 
    // 1364:   DATA_RSHIFT_W   CARRY_BIT, R1
    // 1365:   DATA_WRITE      R1
    // 1366: 
    // 1367:   SET_DATA_WIDTH  W_R1
    // 1368: 
    // 1369:   CCR_OP_W        OP_ooooXXoX
    // 1370: 
    // 1371:   ADDR_PASS       EA
    // 1372:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1373: 
    // 1374:   JUMP_TABLE_A_NEXT_PC
    // 1375:   micro_op_end
    8'h30: begin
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


    // 1376: 
    // 1377: ; //////////////////////////////////////////// TST
    // 1378: ; //
    // 1379: TST:
    // 1380:   decode pg1_JTA TST     $4D         ; TSTA (inh)
    // 1381:   decode pg1_R1  A       $4D         ; TSTA (inh)
    // 1382:                                          
    // 1383:   decode pg1_JTA TST     $5D         ; TSTB (inh)
    // 1384:   decode pg1_R1  B       $5D         ; TSTB (inh)
    // 1385:                              
    // 1386:   decode pg1_JTB TST     $0D $6D $7D ; TST (dir idx ext)
    // 1387:   decode pg1_R1  DMEM_RD $0D $6D $7D ; TST (dir idx ext)
    // 1388: 
    // 1389:   DATA_PASS_A     R1 ; Pass A, B or DMEM
    // 1390: 
    // 1391:   SET_DATA_WIDTH  W_R1
    // 1392: 
    // 1393:   CCR_OP_W        OP_ooooXXXo
    // 1394: 
    // 1395:   JUMP_TABLE_A_NEXT_PC
    // 1396:   micro_op_end
    8'h31: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 1397: 
    // 1398: ; //
    // 1399: ; ////////////////////////////////////////////////////////////////////////////
    // 1400: 
    // 1401: 
    // 1402: 
    // 1403: ; ////////////////////////////////////////////////////////////////////////////
    // 1404: ;                        JUMP & BRANCH INSTRUCTIONS
    // 1405: ; ////////////////////////////////////////////////////////////////////////////
    // 1406: ; //
    // 1407: 
    // 1408: ; //////////////////////////////////////////// BRANCH
    // 1409: ; //
    // 1410: BRANCH:
    // 1411:   decode pg1_JTA BRANCH $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1412:   decode pg1_JTB JMP    $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1413:   decode pg1_R1  PC     $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1414:   decode pg1_R2  EA     $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1415:                                             
    // 1416:   decode pg1_JTA BRANCH $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1417:   decode pg1_JTB JMP    $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1418:   decode pg1_R1  PC     $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1419:   decode pg1_R2  EA     $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1420:                                             
    // 1421:   decode pg1_JTA BRANCH $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1422:   decode pg1_JTB JMP    $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1423:   decode pg1_R1  PC     $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1424:   decode pg1_R2  EA     $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1425:                                             
    // 1426:   decode pg1_JTA BRANCH $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1427:   decode pg1_JTB JMP    $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1428:   decode pg1_R1  PC     $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1429:   decode pg1_R2  EA     $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1430:                                             
    // 1431:   decode pg1_JTA BRANCH $16             ; LBRA On page 1!
    // 1432:   decode pg1_JTB JMP    $16             ; LBRA
    // 1433:   decode pg1_R1  PC     $16             ; LBRA 
    // 1434:   decode pg1_R2  EA     $16             ; LBRA 
    // 1435:                 
    // 1436:   decode pg1_JTA BRANCH $8D $17         ; BSR LBSR // FIXME could do this without JUMP_TABLE_A
    // 1437:   decode pg1_JTB JSR    $8D $17         ; BSR LBSR // FIXME check if smaller area
    // 1438:   decode pg1_R1  PC     $8D $17         ; BSR LBSR
    // 1439:   decode pg1_R2  EA     $8D $17         ; BSR LBSR
    // 1440:   decode pg1_AR  S      $8D $17         ; BSR LBSR
    // 1441:                             
    // 1442: ; Another LBRA hidden on Page 2!
    // 1443:   decode pg2_JTA BRANCH $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1444:   decode pg2_JTB JMP    $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1445:   decode pg2_R1  PC     $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1446:   decode pg2_R2  EA     $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1447:                                                                   
    // 1448:   decode pg2_JTA BRANCH $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1449:   decode pg2_JTB JMP    $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1450:   decode pg2_R1  PC     $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1451:   decode pg2_R2  EA     $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1452:                                                                   
    // 1453:   decode pg2_JTA BRANCH $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1454:   decode pg2_JTB JMP    $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1455:   decode pg2_R1  PC     $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1456:   decode pg2_R2  EA     $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1457:                                                                   
    // 1458:   decode pg2_JTA BRANCH $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1459:   decode pg2_JTB JMP    $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1460:   decode pg2_R1  PC     $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1461:   decode pg2_R2  EA     $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1462: 
    // 1463:   DATA_ADD        R1, IDATA ; PC + signed offset
    // 1464:   DATA_WRITE      EA
    // 1465: 
    // 1466:   SET_DATA_WIDTH  W_R1
    // 1467: 
    // 1468:   IF              BRANCH_COND ; only valid in a JTA word
    // 1469:   BRANCH_TABLE_B
    // 1470:   micro_op_end
    8'h32: begin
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


    // 1471: 
    // 1472: ; //////////////////////////////////////////// NOP
    // 1473: ; //
    // 1474: ; Fall through ^^^
    // 1475: NOP:
    // 1476: GO_NEW_PC:
    // 1477:   decode pg1_JTA NOP $12 ; NOP(inh)
    // 1478: 
    // 1479:   JUMP_TABLE_A_NEXT_PC
    // 1480:   micro_op_end
    8'h33: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
    end


    // 1481: 
    // 1482: ; //////////////////////////////////////////// SYNC
    // 1483: ; //
    // 1484: SYNC:
    // 1485:   decode pg1_JTA SYNC $13 ; SYNC(inh)
    // 1486: 
    // 1487:   IF_NOT          SYNC_OP_REQ ; any line, masks ignored
    // 1488:   BRANCH          SYNC
    // 1489:   micro_op_end
    8'h34: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h34;  // SYNC
      CV_MICRO_SEQ_COND_SEL_O = 4'h5;  // SYNC_OP_REQ
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 1490: 
    // 1491:   ; Masked line: next instruction. Unmasked: this JTA dispatches.
    // 1492:   JUMP_TABLE_A_NEXT_PC
    // 1493:   micro_op_end
    8'h35: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
    end


    // 1494: 
    // 1495: ; //////////////////////////////////////////// JMP
    // 1496: ; //
    // 1497: JMP:
    // 1498:   decode pg1_JTA JMP   $0E $7E ; JMP (dir ext)
    // 1499:   decode pg1_R1  PC    $0E $7E ; JMP (dir ext)
    // 1500:   decode pg1_R2  IDATA $0E $7E ; JMP (dir ext)
    // 1501:                                    
    // 1502:   decode pg1_JTB JMP   $6E     ; JMP (idx)
    // 1503:   decode pg1_R1  PC    $6E     ; JMP (idx)
    // 1504:   decode pg1_R2  EA    $6E     ; JMP (idx)
    // 1505: 
    // 1506:   DATA_PASS_B     R2 ; IDATA or EA
    // 1507:   DATA_WRITE      R1 ; PC
    // 1508: 
    // 1509:   JUMP            GO_NEW_PC ; PC must be written before "JUMP_TABLE_A_NEXT_PC"
    // 1510:   micro_op_end
    8'h36: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h33;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 1511: 
    // 1512: 
    // 1513: ; ////////////////////////////////////////////////////////////////////////////
    // 1514: 
    // 1515: 
    // 1516: 
    // 1517: ; ////////////////////////////////////////////////////////////////////////////
    // 1518: ;                        STACK INSTRUCTIONS
    // 1519: ; ////////////////////////////////////////////////////////////////////////////
    // 1520: ; //
    // 1521: 
    // 1522: 
    // 1523: ; //////////////////////////////////////////// JSR
    // 1524: ; //
    // 1525: JSR:
    // 1526:   decode pg1_JTA JSR   $9D $BD ; JSR (dir ext)
    // 1527:   decode pg1_R1  PC    $9D $BD ; JSR (dir ext)
    // 1528:   decode pg1_R2  IDATA $9D $BD ; JSR (dir ext)
    // 1529:   decode pg1_AR  S     $9D $BD ; JSR (dir ext)
    // 1530:                                  
    // 1531:   decode pg1_JTB JSR   $AD     ; JSR (idx)
    // 1532:   decode pg1_R1  PC    $AD     ; JSR (idx)
    // 1533:   decode pg1_R2  EA    $AD     ; JSR (idx)
    // 1534:   decode pg1_AR  S     $AD     ; JSR (idx)
    // 1535: 
    // 1536:   DATA_PASS_A     R1 ; PC
    // 1537: 
    // 1538:   SET_DATA_WIDTH  W_R1
    // 1539: 
    // 1540:   STACK_PUSH      AR
    // 1541:   DMEM_STORE_W
    // 1542: 
    // 1543:   JUMP            JMP 
    // 1544:   micro_op_end
    8'h37: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h36;  // JMP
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


    // 1545: 
    // 1546: ; //////////////////////////////////////////// RTS
    // 1547: ; //
    // 1548: RTS:
    // 1549:   decode pg1_JTA RTS      $39 ; RTS
    // 1550:   decode pg1_R1  PC       $39 ; RTS
    // 1551:   decode pg1_R2  DMEM_RD  $39 ; RTS
    // 1552:   decode pg1_AR  S        $39 ; RTS
    // 1553: 
    // 1554:   SET_DATA_WIDTH  W_R1
    // 1555:   
    // 1556:   STACK_PULL      AR
    // 1557:   DMEM_LOAD_W
    // 1558:   
    // 1559:   JUMP            JMP
    // 1560:   micro_op_end
    8'h38: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h36;  // JMP
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1561: 
    // 1562: ; //////////////////////////////////////////// RTI
    // 1563: ; //
    // 1564: RTI:
    // 1565:   decode pg1_JTA RTI      $3B ; RTI
    // 1566:   decode pg1_R1  PC       $3B ; RTI
    // 1567:   decode pg1_R2  DMEM_RD  $3B ; RTI
    // 1568:   decode pg1_AR  S        $3B ; RTI
    // 1569:   
    // 1570:   STACK_PULL      ZERO  ; Prime the decode pipeline!
    // 1571:   micro_op_end
    8'h39: begin
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1572: 
    // 1573:   SET_DATA_WIDTH  W_STACK_REG
    // 1574:   
    // 1575:   STACK_PULL      AR
    // 1576:   DMEM_LOAD_W
    // 1577:   micro_op_end
    8'h3a: begin
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1578: 
    // 1579: RTI_CCR:
    // 1580:   DATA_PASS_B     DMEM_RD
    // 1581:   DATA_WRITE      STACK_REG
    // 1582: 
    // 1583:   CCR_OP_W        OP_XXXXXXXX ; FIXME get rid of this requirement
    // 1584:   micro_op_end
    8'h3b: begin
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'h0;  // STACK_REG
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 1585: 
    // 1586: RTI_TEST_E:
    // 1587:   IF_NOT          E_SET
    // 1588:   BRANCH          RTS
    // 1589:   micro_op_end
    8'h3c: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h38;  // RTS
      CV_MICRO_SEQ_COND_SEL_O = 4'h4;  // E_SET
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 1590: 
    // 1591: RTI_PUL_ALL:
    // 1592:   SET_DATA_WIDTH  W_STACK_REG
    // 1593:   
    // 1594:   STACK_PULL      AR
    // 1595:   DMEM_LOAD_W
    // 1596:   
    // 1597:   JUMP            PUL_LOOP
    // 1598:   micro_op_end
    8'h3d: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h40;  // PUL_LOOP
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1599: 
    // 1600: 
    // 1601: ; //////////////////////////////////////////// PULS PULU
    // 1602: ; //
    // 1603: PUL:
    // 1604:   decode pg1_JTA PUL  $35 ; PULS
    // 1605:   decode pg1_AR  S    $35 ; PULS
    // 1606: 
    // 1607:   decode pg1_JTA PUL  $37 ; PULU
    // 1608:   decode pg1_AR  U    $37 ; PULU
    // 1609: 
    // 1610:   
    // 1611:   STACK_PULL      ZERO  ; Prime the decode pipeline!
    // 1612:   
    // 1613:   IF              STACK_DONE
    // 1614:   BRANCH          NOP
    // 1615:   micro_op_end
    8'h3e: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h33;  // NOP
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1616:   
    // 1617:   SET_DATA_WIDTH  W_STACK_REG
    // 1618:   
    // 1619:   STACK_PULL      AR
    // 1620:   DMEM_LOAD_W
    // 1621:   
    // 1622:   IF              STACK_DONE
    // 1623:   BRANCH          PUL_DONE
    // 1624:   micro_op_end
    8'h3f: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h41;  // PUL_DONE
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1625: 
    // 1626: PUL_LOOP:
    // 1627:   DATA_PASS_B     DMEM_RD
    // 1628:   DATA_WRITE      STACK_REG
    // 1629: 
    // 1630:   CCR_OP_W        OP_XXXXXXXX ; FIXME get rid of this requirement
    // 1631:   
    // 1632:   SET_DATA_WIDTH  W_STACK_REG
    // 1633: 
    // 1634:   STACK_PULL      AR
    // 1635:   DMEM_LOAD_W
    // 1636: 
    // 1637:   IF_NOT          STACK_DONE
    // 1638:   BRANCH          PUL_LOOP
    // 1639:   micro_op_end
    8'h40: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h40;  // PUL_LOOP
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


    // 1640: 
    // 1641: PUL_DONE:
    // 1642:   DATA_PASS_B     DMEM_RD
    // 1643:   DATA_WRITE      STACK_REG
    // 1644: 
    // 1645:   CCR_OP_W        OP_XXXXXXXX ; FIXME get rid of this requirement
    // 1646: 
    // 1647:   JUMP            GO_NEW_PC ; PC must be written before "JUMP_TABLE_A_NEXT_PC" FIXME?
    // 1648:   micro_op_end
    8'h41: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h33;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'h0;  // STACK_REG
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 1649: 
    // 1650: 
    // 1651: ; //////////////////////////////////////////// PSHS PSHU
    // 1652: ; //
    // 1653: PSH:
    // 1654:   decode pg1_JTA PSH   $34 ; PSHS
    // 1655:   decode pg1_AR  S     $34 ; PSHS
    // 1656: 
    // 1657:   decode pg1_JTA PSH   $36 ; PSHU
    // 1658:   decode pg1_AR  U     $36 ; PSHU
    // 1659:   
    // 1660:   STACK_PUSH      ZERO  ; Prime the decode pipeline!
    // 1661: 
    // 1662:   IF              STACK_DONE
    // 1663:   BRANCH          NOP
    // 1664:   micro_op_end
    8'h42: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h33;  // NOP
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_STACK_OP_O = 2'h2;  // STACK_OP_PUSH
    end


    // 1665:   
    // 1666: PSH_LOOP:
    // 1667:   DATA_PASS_A     STACK_REG
    // 1668:   
    // 1669:   SET_DATA_WIDTH  W_STACK_REG
    // 1670: 
    // 1671:   STACK_PUSH      AR
    // 1672:   DMEM_STORE_W
    // 1673: 
    // 1674:   IF_NOT          STACK_DONE
    // 1675:   BRANCH          PSH_LOOP
    // 1676:   micro_op_end
    8'h43: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h43;  // PSH_LOOP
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


    // 1677: 
    // 1678:   JUMP_TABLE_A_NEXT_PC
    // 1679:   micro_op_end
    8'h44: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
    end


    // 1680: 
    // 1681: 
    // 1682: ; ////////////////////////////////////////////////////////////////////////////
    // 1683: 
    // 1684: 
    // 1685:   ORG  $FF
    // 1686: 
    // 1687: TRAP:
    // 1688: 
    // 1689:   JUMP            TRAP
    // 1690:   micro_op_end
    8'hff: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'hff;  // TRAP
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 1691: 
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
