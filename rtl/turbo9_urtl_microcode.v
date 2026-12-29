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
    // 0089:   ;   R2 is reset to DMEM_RD
    // 0090:   ;   IDATA is reset to $FFFE
    // 0091: 
    // 0092:   decode pg1_JTA INTERRUPT  $3F ; SWI
    // 0093:   decode pg1_AR  S          $3F ; SWI
    // 0094:   decode pg1_R1  PC         $3F ; SWI
    // 0095:   decode pg1_R2  DMEM_RD    $3F ; SWI
    // 0096: 
    // 0097:   decode pg2_JTA INTERRUPT  $3F ; SWI2
    // 0098:   decode pg2_AR  S          $3F ; SWI2
    // 0099:   decode pg2_R1  PC         $3F ; SWI2
    // 0100:   decode pg2_R2  DMEM_RD    $3F ; SWI2
    // 0101: 
    // 0102:   decode pg3_JTA INTERRUPT  $3F ; SWI3
    // 0103:   decode pg3_AR  S          $3F ; SWI3
    // 0104:   decode pg3_R1  PC         $3F ; SWI3
    // 0105:   decode pg3_R2  DMEM_RD    $3F ; SWI3
    // 0106: 
    // 0107:   STACK_PUSH      ZERO  ; Prime the decode pipeline!
    // 0108: 
    // 0109:   CCR_OP_W        OP_Xooooooo ; Set E per INTERRUPT_FLAGS
    // 0110: 
    // 0111:   IF              STACK_DONE
    // 0112:   BRANCH          INTERRUPT_GO_VEC
    // 0113:   micro_op_end
    8'h00: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h2;  // INTERRUPT_GO_VEC
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_CCR_OP_O = 4'h6;  // OP_XOOOOOOO
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_STACK_OP_O = 2'h2;  // STACK_OP_PUSH
    end


    // 0114: 
    // 0115: INTERRUPT_LOOP:
    // 0116:   DATA_PASS_A     STACK_REG
    // 0117: 
    // 0118:   SET_DATA_WIDTH  W_STACK_REG
    // 0119: 
    // 0120:   STACK_PUSH      AR
    // 0121:   DMEM_STORE_W
    // 0122: 
    // 0123:   IF_NOT          STACK_DONE
    // 0124:   BRANCH          INTERRUPT_LOOP
    // 0125:   micro_op_end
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


    // 0126: 
    // 0127:   ; R1 is PC
    // 0128:   ; R2 is DMEM_RD
    // 0129: 
    // 0130: INTERRUPT_GO_VEC:
    // 0131:   SET_DATA_WIDTH  W_16
    // 0132: 
    // 0133:   ADDR_PASS       IDATA ; Interrupt vector
    // 0134:   DMEM_LOAD_W
    // 0135: 
    // 0136:   CCR_OP_W        OP_oXoXoooo ; Set I & F per INTERRUPT_FLAGS
    // 0137: 
    // 0138:   JUMP            JMP
    // 0139:   micro_op_end
    8'h02: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h31;  // JMP
      CV_ADDR_ALU_REG_SEL_O = 4'he;  // IDATA
      CV_DATA_WIDTH_SEL_O = 3'h3;  // W_16
      CV_CCR_OP_O = 4'h7;  // OP_OXOXOOOO
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
    end


    // 0140: 
    // 0141: 
    // 0142: 
    // 0143: ; ////////////////////////////////////////////////////////////////////////////
    // 0144: ;                           LOAD ADDRESSING MODES
    // 0145: ; ////////////////////////////////////////////////////////////////////////////
    // 0146: ; //
    // 0147: LD_DIR_EXT:
    // 0148:   decode pg1_JTA LD_DIR_EXT $99 $B9 ; ADCA (dir ext)
    // 0149:   decode pg1_JTA LD_DIR_EXT $D9 $F9 ; ADCB (dir ext)
    // 0150:   ;                               
    // 0151:   decode pg1_JTA LD_DIR_EXT $9B $BB ; ADDA (dir ext)
    // 0152:   decode pg1_JTA LD_DIR_EXT $DB $FB ; ADDB (dir ext)
    // 0153:   decode pg1_JTA LD_DIR_EXT $D3 $F3 ; ADDD (dir ext)
    // 0154: ; //                              
    // 0155:   decode pg1_JTA LD_DIR_EXT $94 $B4 ; ANDA (dir ext)
    // 0156:   decode pg1_JTA LD_DIR_EXT $D4 $F4 ; ANDB (dir ext)
    // 0157: ; //                              
    // 0158:   decode pg1_JTA LD_DIR_EXT $08 $78 ; ASL LSL (dir ext)
    // 0159: ; //                              
    // 0160:   decode pg1_JTA LD_DIR_EXT $07 $77 ; ASR (dir ext)
    // 0161: ; //                              
    // 0162:   decode pg1_JTA LD_DIR_EXT $95 $B5 ; BITA (dir ext)
    // 0163:   decode pg1_JTA LD_DIR_EXT $D5 $F5 ; BITB (dir ext)
    // 0164: ; //                              
    // 0165:   decode pg1_JTA LD_DIR_EXT $91 $B1 ; CMPA (dir ext)
    // 0166:   decode pg1_JTA LD_DIR_EXT $D1 $F1 ; CMPB (dir ext)
    // 0167:   decode pg2_JTA LD_DIR_EXT $93 $B3 ; CMPD (dir ext)
    // 0168:   decode pg3_JTA LD_DIR_EXT $9C $BC ; CMPS (dir ext)
    // 0169:   decode pg3_JTA LD_DIR_EXT $93 $B3 ; CMPU (dir ext)
    // 0170:   decode pg1_JTA LD_DIR_EXT $9C $BC ; CMPX (dir ext)
    // 0171:   decode pg2_JTA LD_DIR_EXT $9C $BC ; CMPY (dir ext)
    // 0172: ; //                              
    // 0173:   decode pg1_JTA LD_DIR_EXT $03 $73 ; COM (dir ext)
    // 0174: ; //                              
    // 0175:   decode pg1_JTA LD_DIR_EXT $0A $7A ; DEC (dir ext)
    // 0176: ; //                              
    // 0177:   decode pg1_JTA LD_DIR_EXT $98 $B8 ; EORA (dir ext)
    // 0178:   decode pg1_JTA LD_DIR_EXT $D8 $F8 ; EORB (dir ext)
    // 0179: ; //                              
    // 0180:   decode pg1_JTA LD_DIR_EXT $0C $7C ; INC (dir ext)
    // 0181: ; //                              
    // 0182:   decode pg1_JTA LD_DIR_EXT $96 $B6 ; LDA (dir ext)
    // 0183:   decode pg1_JTA LD_DIR_EXT $D6 $F6 ; LDB (dir ext)
    // 0184:   decode pg1_JTA LD_DIR_EXT $DC $FC ; LDD (dir ext)
    // 0185:   decode pg2_JTA LD_DIR_EXT $DE $FE ; LDS (dir ext)
    // 0186:   decode pg1_JTA LD_DIR_EXT $DE $FE ; LDU (dir ext)
    // 0187:   decode pg1_JTA LD_DIR_EXT $9E $BE ; LDX (dir ext)
    // 0188:   decode pg2_JTA LD_DIR_EXT $9E $BE ; LDY (dir ext)
    // 0189: ; //                              
    // 0190:   decode pg1_JTA LD_DIR_EXT $04 $74 ; LSR (dir ext)
    // 0191: ; //                              
    // 0192:   decode pg1_JTA LD_DIR_EXT $00 $70 ; NEG (dir ext)
    // 0193: ; //                              
    // 0194:   decode pg1_JTA LD_DIR_EXT $9A $BA ; ORA (dir ext)
    // 0195:   decode pg1_JTA LD_DIR_EXT $DA $FA ; ORB (dir ext)
    // 0196: ; //                              
    // 0197:   decode pg1_JTA LD_DIR_EXT $09 $79 ; ROL (dir ext)
    // 0198:   decode pg1_JTA LD_DIR_EXT $06 $76 ; ROR (dir ext)
    // 0199: ; //                              
    // 0200:   decode pg1_JTA LD_DIR_EXT $92 $B2 ; SBCA (dir ext)
    // 0201:   decode pg1_JTA LD_DIR_EXT $D2 $F2 ; SBCB (dir ext)
    // 0202: ; //                              
    // 0203:   decode pg1_JTA LD_DIR_EXT $90 $B0 ; SUBA (dir ext)
    // 0204:   decode pg1_JTA LD_DIR_EXT $D0 $F0 ; SUBB (dir ext)
    // 0205:   decode pg1_JTA LD_DIR_EXT $93 $B3 ; SUBD (dir ext)
    // 0206: ; //                              
    // 0207:   decode pg1_JTA LD_DIR_EXT $0D $7D ; TST (dir ext)
    // 0208: 
    // 0209:   DATA_PASS_B     IDATA
    // 0210:   DATA_WRITE      EA
    // 0211: 
    // 0212:   SET_DATA_WIDTH  W_R1
    // 0213: 
    // 0214:   ADDR_PASS       IDATA
    // 0215:   DMEM_LOAD_W
    // 0216: 
    // 0217:   JUMP_TABLE_B
    // 0218:   micro_op_end
    8'h03: begin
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


    // 0219: 
    // 0220: 
    // 0221: LD_INDEXED:
    // 0222:   decode pg1_JTA LD_INDEXED $A9 ; ADCA (idx)
    // 0223:   decode pg1_JTA LD_INDEXED $E9 ; ADCB (idx)
    // 0224: ; //                            
    // 0225:   decode pg1_JTA LD_INDEXED $AB ; ADDA (idx)
    // 0226:   decode pg1_JTA LD_INDEXED $EB ; ADDB (idx)
    // 0227:   decode pg1_JTA LD_INDEXED $E3 ; ADDD (idx)
    // 0228: ; //                            
    // 0229:   decode pg1_JTA LD_INDEXED $A4 ; ANDA (idx)
    // 0230:   decode pg1_JTA LD_INDEXED $E4 ; ANDB (idx)
    // 0231: ; //                            
    // 0232:   decode pg1_JTA LD_INDEXED $68 ; ASL LSL (idx)
    // 0233: ; //                            
    // 0234:   decode pg1_JTA LD_INDEXED $67 ; ASR (idx)
    // 0235: ; //                            
    // 0236:   decode pg1_JTA LD_INDEXED $A5 ; BITA (idx)
    // 0237:   decode pg1_JTA LD_INDEXED $E5 ; BITB (idx)
    // 0238: ; //                            
    // 0239:   decode pg1_JTA LD_INDEXED $A1 ; CMPA (idx)
    // 0240:   decode pg1_JTA LD_INDEXED $E1 ; CMPB (idx)
    // 0241:   decode pg2_JTA LD_INDEXED $A3 ; CMPD (idx)
    // 0242:   decode pg3_JTA LD_INDEXED $AC ; CMPS (idx)
    // 0243:   decode pg3_JTA LD_INDEXED $A3 ; CMPU (idx)
    // 0244:   decode pg1_JTA LD_INDEXED $AC ; CMPX (idx)
    // 0245:   decode pg2_JTA LD_INDEXED $AC ; CMPY (idx)
    // 0246: ; //                            
    // 0247:   decode pg1_JTA LD_INDEXED $63 ; COM (idx)
    // 0248: ; //                            
    // 0249:   decode pg1_JTA LD_INDEXED $6A ; DEC (idx)
    // 0250: ; //                            
    // 0251:   decode pg1_JTA LD_INDEXED $A8 ; EORA (idx)
    // 0252:   decode pg1_JTA LD_INDEXED $E8 ; EORB (idx)
    // 0253: ; //                            
    // 0254:   decode pg1_JTA LD_INDEXED $6C ; INC (idx)
    // 0255: ; //                            
    // 0256:   decode pg1_JTA LD_INDEXED $A6 ; LDA (idx)
    // 0257:   decode pg1_JTA LD_INDEXED $E6 ; LDB (idx)
    // 0258:   decode pg1_JTA LD_INDEXED $EC ; LDD (idx)
    // 0259:   decode pg2_JTA LD_INDEXED $EE ; LDS (idx)
    // 0260:   decode pg1_JTA LD_INDEXED $EE ; LDU (idx)
    // 0261:   decode pg1_JTA LD_INDEXED $AE ; LDX (idx)
    // 0262:   decode pg2_JTA LD_INDEXED $AE ; LDY (idx)
    // 0263: ; //                            
    // 0264:   decode pg1_JTA LD_INDEXED $64 ; LSR (idx)
    // 0265: ; //                            
    // 0266:   decode pg1_JTA LD_INDEXED $60 ; NEG (idx)
    // 0267: ; //                            
    // 0268:   decode pg1_JTA LD_INDEXED $AA ; ORA (idx)
    // 0269:   decode pg1_JTA LD_INDEXED $EA ; ORB (idx)
    // 0270: ; //                            
    // 0271:   decode pg1_JTA LD_INDEXED $69 ; ROL (idx)
    // 0272:   decode pg1_JTA LD_INDEXED $66 ; ROR (idx)
    // 0273: ; //                            
    // 0274:   decode pg1_JTA LD_INDEXED $A2 ; SBCA (idx)
    // 0275:   decode pg1_JTA LD_INDEXED $E2 ; SBCB (idx)
    // 0276: ; //                            
    // 0277:   decode pg1_JTA LD_INDEXED $A0 ; SUBA (idx)
    // 0278:   decode pg1_JTA LD_INDEXED $E0 ; SUBB (idx)
    // 0279:   decode pg1_JTA LD_INDEXED $A3 ; SUBD (idx)
    // 0280: ; //                            
    // 0281:   decode pg1_JTA LD_INDEXED $6D ; TST (idx)
    // 0282:   
    // 0283:   SET_DATA_WIDTH  W_R1_OR_IND
    // 0284: 
    // 0285:   ADDR_INX_OR_LOAD_IND ; JTA word only (postbyte read live)
    // 0286:   DMEM_LOAD_W ; LOAD_IND can override
    // 0287: 
    // 0288:   IF_NOT          INDIRECT
    // 0289:   BRANCH_TABLE_B
    // 0290:   micro_op_end
    8'h04: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_ADDR_ALU_REG_SEL_O = 4'h0;  // INDEXED
      CV_DATA_WIDTH_SEL_O = 3'h1;  // W_R1_OR_IND
      CV_MICRO_SEQ_COND_SEL_O = 4'h1;  // INDIRECT
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
    end


    // 0291: 
    // 0292: LD_INDIRECT:
    // 0293:   DATA_PASS_B     DMEM_RD
    // 0294:   DATA_WRITE      EA
    // 0295:   
    // 0296:   SET_DATA_WIDTH  W_R1
    // 0297: 
    // 0298:   ADDR_PASS       DMEM_RD
    // 0299:   DMEM_LOAD_W
    // 0300: 
    // 0301:   JUMP_TABLE_B
    // 0302:   micro_op_end
    8'h05: begin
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


    // 0303: ; //
    // 0304: ; ////////////////////////////////////////////////////////////////////////////
    // 0305: 
    // 0306: 
    // 0307: ; ////////////////////////////////////////////////////////////////////////////
    // 0308: ;                           STORE ADDRESSING MODES
    // 0309: ; ////////////////////////////////////////////////////////////////////////////
    // 0310: ; //
    // 0311: ST_INDEXED:
    // 0312:   decode pg1_JTA ST_INDEXED $6F ; CLR(idx)
    // 0313: ; //                                
    // 0314:   decode pg1_JTA ST_INDEXED $6E ; JMP(idx)
    // 0315: ; //                                
    // 0316:   decode pg1_JTA ST_INDEXED $AD ; JSR (idx)
    // 0317: ; //                                
    // 0318:   decode pg1_JTA ST_INDEXED $32 ; LEAS(inh)
    // 0319:   decode pg1_JTA ST_INDEXED $33 ; LEAU(inh)
    // 0320:   decode pg1_JTA ST_INDEXED $30 ; LEAX(inh)
    // 0321:   decode pg1_JTA ST_INDEXED $31 ; LEAY(inh)
    // 0322: ; //                                
    // 0323:   decode pg1_JTA ST_INDEXED $A7 ; STA (idx)
    // 0324:   decode pg1_JTA ST_INDEXED $E7 ; STB (idx)
    // 0325:   decode pg1_JTA ST_INDEXED $ED ; STD (idx)
    // 0326:   decode pg2_JTA ST_INDEXED $EF ; STS (idx)
    // 0327:   decode pg1_JTA ST_INDEXED $EF ; STU (idx)
    // 0328:   decode pg1_JTA ST_INDEXED $AF ; STX (idx)
    // 0329:   decode pg2_JTA ST_INDEXED $AF ; STY (idx)
    // 0330:   
    // 0331:   SET_DATA_WIDTH  W_R1_OR_IND
    // 0332: 
    // 0333:   ADDR_INX_OR_LOAD_IND ; JTA word only (postbyte read live)
    // 0334: 
    // 0335:   IF_NOT          INDIRECT
    // 0336:   BRANCH_TABLE_B
    // 0337:   micro_op_end
    8'h06: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_ADDR_ALU_REG_SEL_O = 4'h0;  // INDEXED
      CV_DATA_WIDTH_SEL_O = 3'h1;  // W_R1_OR_IND
      CV_MICRO_SEQ_COND_SEL_O = 4'h1;  // INDIRECT
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0338: 
    // 0339: ST_INDIRECT:
    // 0340:   DATA_PASS_B     DMEM_RD
    // 0341:   DATA_WRITE      EA
    // 0342:   
    // 0343:   JUMP_TABLE_B
    // 0344:   micro_op_end
    8'h07: begin
      CV_MICRO_SEQ_OP_O = 2'h1;  // OP_JUMP_TABLE_B
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0345: 
    // 0346: ; //
    // 0347: ; ////////////////////////////////////////////////////////////////////////////
    // 0348: 
    // 0349: 
    // 0350: ; ////////////////////////////////////////////////////////////////////////////
    // 0351: ;                           INHERENT INSTRUCTIONS
    // 0352: ; ////////////////////////////////////////////////////////////////////////////
    // 0353: ; //
    // 0354: 
    // 0355: ; //////////////////////////////////////////// ABX
    // 0356: ; //
    // 0357: ABX:
    // 0358:   decode pg1_JTA ABX $3A ; ABX(inh)
    // 0359:   decode pg1_R1  X   $3A ; ABX(inh)
    // 0360:   decode pg1_R2  B   $3A ; ABX(inh)
    // 0361: 
    // 0362:   DATA_ADD        R1, R2
    // 0363:   DATA_WRITE      R1
    // 0364: 
    // 0365:   JUMP_TABLE_A_NEXT_PC
    // 0366:   micro_op_end
    8'h08: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0367: 
    // 0368: ; //////////////////////////////////////////// EXG
    // 0369: ; //
    // 0370: EXG:
    // 0371:   decode pg1_JTA EXG $1E ; EXG(inh)
    // 0372: ; R1 = postbyte[7:0] $1E ; EXG(inh)
    // 0373: ; R2 = postbyte[3:0] $1E ; EXG(inh)
    // 0374: 
    // 0375:   DATA_PASS_A     R1
    // 0376:   DATA_WRITE      EA
    // 0377:   micro_op_end
    8'h09: begin
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0378: 
    // 0379:   DATA_PASS_A     R2
    // 0380:   DATA_WRITE      R1
    // 0381:   
    // 0382:   CCR_OP_W        OP_XXXXXXXX ; Just in case CCR is destination
    // 0383:   micro_op_end
    8'h0a: begin
      CV_DATA_ALU_A_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0384: 
    // 0385:   DATA_PASS_A     EA
    // 0386:   DATA_WRITE      R2
    // 0387: 
    // 0388:   CCR_OP_W        OP_XXXXXXXX ; Just in case CCR is destination
    // 0389: 
    // 0390:   JUMP            GO_NEW_PC ; Just in case PC is destination
    // 0391:   micro_op_end
    8'h0b: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h30;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0392: 
    // 0393: 
    // 0394: ; //////////////////////////////////////////// LEA S or U
    // 0395: ; //
    // 0396: LEA_SU:
    // 0397:   decode pg1_JTB LEA_SU $32 ; LEAS(inh)
    // 0398:   decode pg1_R1  S      $32 ; LEAS(inh)
    // 0399:                             
    // 0400:   decode pg1_JTB LEA_SU $33 ; LEAU(inh)
    // 0401:   decode pg1_R1  U      $33 ; LEAU(inh)
    // 0402: 
    // 0403:   DATA_PASS_B     EA
    // 0404:   DATA_WRITE      R1
    // 0405: 
    // 0406:   JUMP_TABLE_A_NEXT_PC
    // 0407:   micro_op_end
    8'h0c: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h4;  // EA
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0408: 
    // 0409: ; //////////////////////////////////////////// LEA X or Y
    // 0410: ; //
    // 0411: LEA_XY:
    // 0412:   decode pg1_JTB LEA_XY $30 ; LEAX(inh)
    // 0413:   decode pg1_R1  X      $30 ; LEAX(inh)
    // 0414:                             
    // 0415:   decode pg1_JTB LEA_XY $31 ; LEAY(inh)
    // 0416:   decode pg1_R1  Y      $31 ; LEAY(inh)
    // 0417: 
    // 0418:   DATA_PASS_B     EA
    // 0419:   DATA_WRITE      R1
    // 0420: 
    // 0421:   SET_DATA_WIDTH  W_R1
    // 0422: 
    // 0423:   CCR_OP_W        OP_oooooXoo 
    // 0424: 
    // 0425:   JUMP_TABLE_A_NEXT_PC
    // 0426:   micro_op_end
    8'h0d: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h4;  // EA
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h1;  // OP_OOOOOXOO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0427: 
    // 0428: ; //////////////////////////////////////////// EMUL EMULS IDIV EDIV EDIVS IDIVS FDIV
    // 0429: ; //
    // 0430: SAU16:
    // 0431:   decode pg1_JTA SAU16 $14 ; EMUL (inh)
    // 0432:   decode pg1_R2  Y     $14 ; EMUL (inh)
    // 0433:   decode pg1_R1  D     $14 ; EMUL (inh)
    // 0434: 
    // 0435:   decode pg1_JTA SAU16 $15 ; EMULS (inh)
    // 0436:   decode pg1_R2  Y     $15 ; EMULS (inh)
    // 0437:   decode pg1_R1  D     $15 ; EMULS (inh)
    // 0438: 
    // 0439:   decode pg1_JTA SAU16 $18 ; IDIV (inh)
    // 0440:   decode pg1_R2  D     $18 ; IDIV (inh)
    // 0441:   decode pg1_R1  X     $18 ; IDIV (inh)
    // 0442: 
    // 0443:   decode pg2_JTA SAU16 $14 ; EDIV (inh)
    // 0444:   decode pg2_R2  D     $14 ; EDIV (inh)
    // 0445:   decode pg2_R1  Y     $14 ; EDIV (inh)
    // 0446:  
    // 0447:   decode pg2_JTA SAU16 $15 ; EDIVS (inh)
    // 0448:   decode pg2_R2  D     $15 ; EDIVS (inh)
    // 0449:   decode pg2_R1  Y     $15 ; EDIVS (inh)
    // 0450:   
    // 0451:   decode pg2_JTA SAU16 $19 ; FDIV (inh)
    // 0452:   decode pg2_R2  D     $19 ; FDIV (inh)
    // 0453:   decode pg2_R1  X     $19 ; FDIV (inh)
    // 0454: 
    // 0455:   decode pg2_JTA SAU16 $18 ; IDIVS (inh)
    // 0456:   decode pg2_R2  D     $18 ; IDIVS (inh)
    // 0457:   decode pg2_R1  X     $18 ; IDIVS (inh)
    // 0458: 
    // 0459:   DATA_SAU_EN
    // 0460: 
    // 0461:   IF_NOT          SAU_DONE
    // 0462:   BRANCH          SAU16
    // 0463:   micro_op_end
    8'h0e: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'he;  // SAU16
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_MICRO_SEQ_COND_SEL_O = 4'h3;  // SAU_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0464: 
    // 0465: SAU16_DONE:
    // 0466: 
    // 0467:   DATA_SAU_DONE
    // 0468:   DATA_WRITE      R2
    // 0469: 
    // 0470:   JUMP            SAU8_DONE
    // 0471:   micro_op_end
    8'h0f: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h11;  // SAU8_DONE
      CV_DATA_ALU_WR_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_OP_O = 3'h7;  // SAU
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0472: 
    // 0473: ; //////////////////////////////////////////// DAA MUL
    // 0474: ; //
    // 0475: SAU8:
    // 0476:   decode pg1_JTA SAU8 $19 ; DAA (inh)
    // 0477:   decode pg1_R1  D    $19 ; DAA (inh)
    // 0478: 
    // 0479:   decode pg1_JTA SAU8 $3D ; MUL (inh)
    // 0480:   decode pg1_R1  D    $3D ; MUL (inh)
    // 0481: 
    // 0482:   DATA_SAU_EN
    // 0483: 
    // 0484:   IF_NOT          SAU_DONE
    // 0485:   BRANCH          SAU8
    // 0486:   micro_op_end
    8'h10: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h10;  // SAU8
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_MICRO_SEQ_COND_SEL_O = 4'h3;  // SAU_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0487: 
    // 0488: SAU8_DONE:
    // 0489: 
    // 0490:   DATA_SAU_DONE
    // 0491:   DATA_WRITE      R1
    // 0492: 
    // 0493:   CCR_OP_W        OP_ooooXXXX ; SAU masks correct bits
    // 0494: 
    // 0495:   JUMP_TABLE_A_NEXT_PC
    // 0496:   micro_op_end
    8'h11: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h7;  // SAU
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
    end


    // 0497: 
    // 0498: ; //////////////////////////////////////////// SEX (in 1 micro-cycle!)
    // 0499: ; //
    // 0500: SEX:
    // 0501:   decode pg1_JTA SEX  $1D ; SEX(inh)
    // 0502:   decode pg1_R1  D    $1D ; SEX(inh)
    // 0503:   decode pg1_R2  SEXB $1D ; SEX(inh)
    // 0504: 
    // 0505:   DATA_PASS_B     R2
    // 0506:   DATA_WRITE      R1
    // 0507:   
    // 0508:   SET_DATA_WIDTH  W_R1
    // 0509: 
    // 0510:   CCR_OP_W        OP_ooooXXXo ; INFO Prog Man says V unaffected, datasheet says v=0
    // 0511: 
    // 0512:   JUMP_TABLE_A_NEXT_PC
    // 0513:   micro_op_end
    8'h12: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0514: 
    // 0515: ; //////////////////////////////////////////// CPY
    // 0516: ; //
    // 0517: CPY:
    // 0518:   decode pg2_JTA CPY $1F ; CPY (inh)
    // 0519: ; R1 = postbyte[7:0] $1F ; CPY (inh)
    // 0520: ; R2 = postbyte[3:0] $1F ; CPY (inh)
    // 0521: 
    // 0522: ; TODO INFO: could combine this state with SAU states
    // 0523: 
    // 0524:   DATA_SAU_EN ; initalize byte counter from D register
    // 0525:   micro_op_end
    8'h13: begin
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
    end


    // 0526:   
    // 0527: CPY_LOOP:
    // 0528:   DATA_SAU_EN ; enable byte counter
    // 0529: 
    // 0530:   SET_DATA_WIDTH  W_8
    // 0531: 
    // 0532:   ADDR_PASS       RR1_WR2
    // 0533:   DMEM_LOAD_W
    // 0534: 
    // 0535:   IF              SAU_DONE
    // 0536:   BRANCH          GO_NEW_PC
    // 0537:   micro_op_end
    8'h14: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h30;  // GO_NEW_PC
      CV_ADDR_ALU_REG_SEL_O = 4'h4;  // RR1_WR2
      CV_DATA_WIDTH_SEL_O = 3'h4;  // W_8
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_MICRO_SEQ_COND_SEL_O = 4'h3;  // SAU_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
    end


    // 0538:   
    // 0539:   DATA_SAU_EN ; enable byte counter
    // 0540: 
    // 0541:   SET_DATA_WIDTH  W_8
    // 0542: 
    // 0543:   DATA_PASS_B     DMEM_RD
    // 0544: 
    // 0545:   ADDR_PASS       RR1_WR2
    // 0546:   DMEM_STORE_W
    // 0547: 
    // 0548:   JUMP            CPY_LOOP
    // 0549:   micro_op_end
    8'h15: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h14;  // CPY_LOOP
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


    // 0550: 
    // 0551: 
    // 0552: 
    // 0553: ; //////////////////////////////////////////// TFR
    // 0554: ; //
    // 0555: TFR:
    // 0556:   decode pg1_JTA TFR $1F ; TFR(inh)
    // 0557: ; R1 = postbyte[7:0] $1F ; TFR(inh)
    // 0558: ; R2 = postbyte[3:0] $1F ; TFR(inh)
    // 0559: 
    // 0560:   DATA_PASS_A     R1
    // 0561:   DATA_WRITE      R2
    // 0562: 
    // 0563:   CCR_OP_W        OP_XXXXXXXX ; Just in case CCR is destination
    // 0564: 
    // 0565:   JUMP            GO_NEW_PC ; Just in case PC is destination
    // 0566:   micro_op_end
    8'h16: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h30;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 0567: 
    // 0568: ; //
    // 0569: ; ////////////////////////////////////////////////////////////////////////////
    // 0570: 
    // 0571: 
    // 0572: ; ////////////////////////////////////////////////////////////////////////////
    // 0573: ;                        LOAD TYPE INSTRUCTIONS
    // 0574: ; ////////////////////////////////////////////////////////////////////////////
    // 0575: 
    // 0576: ; //////////////////////////////////////////// ADC
    // 0577: ; //
    // 0578: ADC:
    // 0579:   decode pg1_JTA ADC     $89         ; ADCA (imm)
    // 0580:   decode pg1_R1  A       $89         ; ADCA (imm)
    // 0581:   decode pg1_R2  IDATA   $89         ; ADCA (imm)
    // 0582:                                                    
    // 0583:   decode pg1_JTA ADC     $C9         ; ADCB (imm)
    // 0584:   decode pg1_R1  B       $C9         ; ADCB (imm)
    // 0585:   decode pg1_R2  IDATA   $C9         ; ADCB (imm)
    // 0586:                                          
    // 0587:   decode pg1_JTB ADC     $99 $A9 $B9 ; ADCA (dir idx ext)
    // 0588:   decode pg1_R1  A       $99 $A9 $B9 ; ADCA (dir idx ext)
    // 0589:   decode pg1_R2  DMEM_RD $99 $A9 $B9 ; ADCA (dir idx ext)
    // 0590:                                          
    // 0591:   decode pg1_JTB ADC     $D9 $E9 $F9 ; ADCB (dir idx ext)
    // 0592:   decode pg1_R1  B       $D9 $E9 $F9 ; ADCB (dir idx ext)
    // 0593:   decode pg1_R2  DMEM_RD $D9 $E9 $F9 ; ADCB (dir idx ext)
    // 0594: 
    // 0595:   DATA_ADDC       R1, R2
    // 0596:   DATA_WRITE      R1
    // 0597: 
    // 0598:   SET_DATA_WIDTH  W_R1
    // 0599: 
    // 0600:   CCR_OP_W        OP_ooXoXXXX ; H is masked for 16bit
    // 0601: 
    // 0602:   JUMP_TABLE_A_NEXT_PC
    // 0603:   micro_op_end
    8'h17: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h4;  // OP_OOXOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h2;  // CARRY_BIT
    end


    // 0604: 
    // 0605: ; //////////////////////////////////////////// ADD
    // 0606: ; //
    // 0607: ADD:
    // 0608:   decode pg1_JTA ADD     $8B         ; ADDA (imm)
    // 0609:   decode pg1_R1  A       $8B         ; ADDA (imm)
    // 0610:   decode pg1_R2  IDATA   $8B         ; ADDA (imm)
    // 0611:                                                    
    // 0612:   decode pg1_JTA ADD     $CB         ; ADDB (imm)
    // 0613:   decode pg1_R1  B       $CB         ; ADDB (imm)
    // 0614:   decode pg1_R2  IDATA   $CB         ; ADDB (imm)
    // 0615:                                                    
    // 0616:   decode pg1_JTA ADD     $C3         ; ADDD (imm)
    // 0617:   decode pg1_R1  D       $C3         ; ADDD (imm)
    // 0618:   decode pg1_R2  IDATA   $C3         ; ADDD (imm)
    // 0619:                              
    // 0620:   decode pg1_JTB ADD     $9B $AB $BB ; ADDA (dir idx ext)
    // 0621:   decode pg1_R1  A       $9B $AB $BB ; ADDA (dir idx ext)
    // 0622:   decode pg1_R2  DMEM_RD $9B $AB $BB ; ADDA (dir idx ext)
    // 0623:                              
    // 0624:   decode pg1_JTB ADD     $DB $EB $FB ; ADDB (dir idx ext)
    // 0625:   decode pg1_R1  B       $DB $EB $FB ; ADDB (dir idx ext)
    // 0626:   decode pg1_R2  DMEM_RD $DB $EB $FB ; ADDB (dir idx ext)
    // 0627:                              
    // 0628:   decode pg1_JTB ADD     $D3 $E3 $F3 ; ADDD (dir idx ext)
    // 0629:   decode pg1_R1  D       $D3 $E3 $F3 ; ADDD (dir idx ext)
    // 0630:   decode pg1_R2  DMEM_RD $D3 $E3 $F3 ; ADDD (dir idx ext)
    // 0631: 
    // 0632:   DATA_ADD        R1, R2
    // 0633:   DATA_WRITE      R1
    // 0634: 
    // 0635:   SET_DATA_WIDTH  W_R1
    // 0636: 
    // 0637:   CCR_OP_W        OP_ooXoXXXX ; H is masked for 16bit
    // 0638: 
    // 0639:   JUMP_TABLE_A_NEXT_PC
    // 0640:   micro_op_end
    8'h18: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h4;  // OP_OOXOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0641: 
    // 0642: 
    // 0643: ; //////////////////////////////////////////// AND
    // 0644: ; //
    // 0645: AND:
    // 0646:   decode pg1_JTA AND     $84         ; ANDA (imm)
    // 0647:   decode pg1_R1  A       $84         ; ANDA (imm)
    // 0648:   decode pg1_R2  IDATA   $84         ; ANDA (imm)
    // 0649:                                                    
    // 0650:   decode pg1_JTA AND     $C4         ; ANDB (imm)
    // 0651:   decode pg1_R1  B       $C4         ; ANDB (imm)
    // 0652:   decode pg1_R2  IDATA   $C4         ; ANDB (imm)
    // 0653:                                      
    // 0654:   decode pg1_JTB AND     $94 $A4 $B4 ; ANDA (dir idx ext)
    // 0655:   decode pg1_R1  A       $94 $A4 $B4 ; ANDA (dir idx ext)
    // 0656:   decode pg1_R2  DMEM_RD $94 $A4 $B4 ; ANDA (dir idx ext)
    // 0657:                                      
    // 0658:   decode pg1_JTB AND     $D4 $E4 $F4 ; ANDB (dir idx ext)
    // 0659:   decode pg1_R1  B       $D4 $E4 $F4 ; ANDB (dir idx ext)
    // 0660:   decode pg1_R2  DMEM_RD $D4 $E4 $F4 ; ANDB (dir idx ext)
    // 0661: 
    // 0662:   DATA_AND        R1, R2
    // 0663:   DATA_WRITE      R1
    // 0664: 
    // 0665:   SET_DATA_WIDTH  W_R1
    // 0666: 
    // 0667:   CCR_OP_W        OP_ooooXXXo 
    // 0668: 
    // 0669:   JUMP_TABLE_A_NEXT_PC
    // 0670:   micro_op_end
    8'h19: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h4;  // A_AND_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0671: 
    // 0672: ANDCC:
    // 0673:   decode pg1_JTA ANDCC $1C ; ANDCC (imm)
    // 0674:   decode pg1_R1  CCR   $1C ; ANDCC (imm)
    // 0675:   decode pg1_R2  IDATA $1C ; ANDCC (imm)
    // 0676: 
    // 0677:   DATA_AND        R1, R2
    // 0678:   DATA_WRITE      R1
    // 0679: 
    // 0680:   SET_DATA_WIDTH  W_R1
    // 0681: 
    // 0682:   CCR_OP_W        OP_XXXXXXXX ; INFO: Never in a JTA micro-op!
    // 0683: 
    // 0684:   JUMP            GO_NEW_PC
    // 0685:   micro_op_end
    8'h1a: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h30;  // GO_NEW_PC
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


    // 0686: 
    // 0687: ; //////////////////////////////////////////// BIT
    // 0688: ; //
    // 0689: BIT:
    // 0690:   decode pg1_JTA BIT     $85         ; BITA (imm)
    // 0691:   decode pg1_R1  A       $85         ; BITA (imm)
    // 0692:   decode pg1_R2  IDATA   $85         ; BITA (imm)
    // 0693:                                                 
    // 0694:   decode pg1_JTA BIT     $C5         ; BITB (imm)
    // 0695:   decode pg1_R1  B       $C5         ; BITB (imm)
    // 0696:   decode pg1_R2  IDATA   $C5         ; BITB (imm)
    // 0697:                              
    // 0698:   decode pg1_JTB BIT     $95 $A5 $B5 ; BITA (dir idx ext)
    // 0699:   decode pg1_R1  A       $95 $A5 $B5 ; BITA (dir idx ext)
    // 0700:   decode pg1_R2  DMEM_RD $95 $A5 $B5 ; BITA (dir idx ext)
    // 0701:                              
    // 0702:   decode pg1_JTB BIT     $D5 $E5 $F5 ; BITB (dir idx ext)
    // 0703:   decode pg1_R1  B       $D5 $E5 $F5 ; BITB (dir idx ext)
    // 0704:   decode pg1_R2  DMEM_RD $D5 $E5 $F5 ; BITB (dir idx ext)
    // 0705: 
    // 0706:   DATA_AND        R1, R2
    // 0707: 
    // 0708:   SET_DATA_WIDTH  W_R1
    // 0709: 
    // 0710:   CCR_OP_W        OP_ooooXXXo 
    // 0711: 
    // 0712:   JUMP_TABLE_A_NEXT_PC
    // 0713:   micro_op_end
    8'h1b: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_OP_O = 3'h4;  // A_AND_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0714: 
    // 0715: ; //////////////////////////////////////////// CMP
    // 0716: ; //
    // 0717: CMP:
    // 0718:   decode pg1_JTA CMP     $81         ; CMPA (imm)
    // 0719:   decode pg1_R1  A       $81         ; CMPA (imm)
    // 0720:   decode pg1_R2  IDATA   $81         ; CMPA (imm)
    // 0721:                                                
    // 0722:   decode pg1_JTA CMP     $C1         ; CMPB (imm)
    // 0723:   decode pg1_R1  B       $C1         ; CMPB (imm)
    // 0724:   decode pg1_R2  IDATA   $C1         ; CMPB (imm)
    // 0725:                                                
    // 0726:   decode pg2_JTA CMP     $83         ; CMPD (imm)
    // 0727:   decode pg2_R1  D       $83         ; CMPD (imm)
    // 0728:   decode pg2_R2  IDATA   $83         ; CMPD (imm)
    // 0729:                                                
    // 0730:   decode pg3_JTA CMP     $8C         ; CMPS (imm)
    // 0731:   decode pg3_R1  S       $8C         ; CMPS (imm)
    // 0732:   decode pg3_R2  IDATA   $8C         ; CMPS (imm)
    // 0733:                                                
    // 0734:   decode pg3_JTA CMP     $83         ; CMPU (imm)
    // 0735:   decode pg3_R1  U       $83         ; CMPU (imm)
    // 0736:   decode pg3_R2  IDATA   $83         ; CMPU (imm)
    // 0737:                                                
    // 0738:   decode pg1_JTA CMP     $8C         ; CMPX (imm)
    // 0739:   decode pg1_R1  X       $8C         ; CMPX (imm)
    // 0740:   decode pg1_R2  IDATA   $8C         ; CMPX (imm)
    // 0741:                                                
    // 0742:   decode pg2_JTA CMP     $8C         ; CMPY (imm)
    // 0743:   decode pg2_R1  Y       $8C         ; CMPY (imm)
    // 0744:   decode pg2_R2  IDATA   $8C         ; CMPY (imm)
    // 0745:                              
    // 0746:   decode pg1_JTB CMP     $91 $A1 $B1 ; CMPA (dir idx ext)
    // 0747:   decode pg1_R1  A       $91 $A1 $B1 ; CMPA (dir idx ext)
    // 0748:   decode pg1_R2  DMEM_RD $91 $A1 $B1 ; CMPA (dir idx ext)
    // 0749:                              
    // 0750:   decode pg1_JTB CMP     $D1 $E1 $F1 ; CMPB (dir idx ext)
    // 0751:   decode pg1_R1  B       $D1 $E1 $F1 ; CMPB (dir idx ext)
    // 0752:   decode pg1_R2  DMEM_RD $D1 $E1 $F1 ; CMPB (dir idx ext)
    // 0753:                              
    // 0754:   decode pg2_JTB CMP     $93 $A3 $B3 ; CMPD (dir idx ext)
    // 0755:   decode pg2_R1  D       $93 $A3 $B3 ; CMPD (dir idx ext)
    // 0756:   decode pg2_R2  DMEM_RD $93 $A3 $B3 ; CMPD (dir idx ext)
    // 0757:                              
    // 0758:   decode pg3_JTB CMP     $9C $AC $BC ; CMPS (dir idx ext)
    // 0759:   decode pg3_R1  S       $9C $AC $BC ; CMPS (dir idx ext)
    // 0760:   decode pg3_R2  DMEM_RD $9C $AC $BC ; CMPS (dir idx ext)
    // 0761:                              
    // 0762:   decode pg3_JTB CMP     $93 $A3 $B3 ; CMPU (dir idx ext)
    // 0763:   decode pg3_R1  U       $93 $A3 $B3 ; CMPU (dir idx ext)
    // 0764:   decode pg3_R2  DMEM_RD $93 $A3 $B3 ; CMPU (dir idx ext)
    // 0765:                              
    // 0766:   decode pg1_JTB CMP     $9C $AC $BC ; CMPX (dir idx ext)
    // 0767:   decode pg1_R1  X       $9C $AC $BC ; CMPX (dir idx ext)
    // 0768:   decode pg1_R2  DMEM_RD $9C $AC $BC ; CMPX (dir idx ext)
    // 0769:                              
    // 0770:   decode pg2_JTB CMP     $9C $AC $BC ; CMPY (dir idx ext)
    // 0771:   decode pg2_R1  Y       $9C $AC $BC ; CMPY (dir idx ext)
    // 0772:   decode pg2_R2  DMEM_RD $9C $AC $BC ; CMPY (dir idx ext)
    // 0773: 
    // 0774:   DATA_SUB        R1, R2
    // 0775: 
    // 0776:   SET_DATA_WIDTH  W_R1
    // 0777: 
    // 0778:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 0779: 
    // 0780:   JUMP_TABLE_A_NEXT_PC
    // 0781:   micro_op_end
    8'h1c: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0782: 
    // 0783: ; //////////////////////////////////////////// EOR
    // 0784: ; //
    // 0785: EOR:
    // 0786:   decode pg1_JTA EOR     $88         ; EORA (imm)
    // 0787:   decode pg1_R1  A       $88         ; EORA (imm)
    // 0788:   decode pg1_R2  IDATA   $88         ; EORA (imm)
    // 0789:                                                 
    // 0790:   decode pg1_JTA EOR     $C8         ; EORB (imm)
    // 0791:   decode pg1_R1  B       $C8         ; EORB (imm)
    // 0792:   decode pg1_R2  IDATA   $C8         ; EORB (imm)
    // 0793:                              
    // 0794:   decode pg1_JTB EOR     $98 $A8 $B8 ; EORA (dir idx ext)
    // 0795:   decode pg1_R1  A       $98 $A8 $B8 ; EORA (dir idx ext)
    // 0796:   decode pg1_R2  DMEM_RD $98 $A8 $B8 ; EORA (dir idx ext)
    // 0797:                              
    // 0798:   decode pg1_JTB EOR     $D8 $E8 $F8 ; EORB (dir idx ext)
    // 0799:   decode pg1_R1  B       $D8 $E8 $F8 ; EORB (dir idx ext)
    // 0800:   decode pg1_R2  DMEM_RD $D8 $E8 $F8 ; EORB (dir idx ext)
    // 0801: 
    // 0802:   DATA_XOR        R1, R2
    // 0803:   DATA_WRITE      R1
    // 0804: 
    // 0805:   SET_DATA_WIDTH  W_R1
    // 0806: 
    // 0807:   CCR_OP_W        OP_ooooXXXo 
    // 0808: 
    // 0809:   JUMP_TABLE_A_NEXT_PC
    // 0810:   micro_op_end
    8'h1d: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h6;  // A_XOR_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0811: 
    // 0812: ; //////////////////////////////////////////// LD
    // 0813: ; //
    // 0814: LD:
    // 0815:   decode pg1_JTA LD      $86         ; LDA (imm)
    // 0816:   decode pg1_R1  A       $86         ; LDA (imm)
    // 0817:   decode pg1_R2  IDATA   $86         ; LDA (imm)
    // 0818:                                                 
    // 0819:   decode pg1_JTA LD      $C6         ; LDB (imm)
    // 0820:   decode pg1_R1  B       $C6         ; LDB (imm)
    // 0821:   decode pg1_R2  IDATA   $C6         ; LDB (imm)
    // 0822:                                                 
    // 0823:   decode pg1_JTA LD      $CC         ; LDD (imm)
    // 0824:   decode pg1_R1  D       $CC         ; LDD (imm)
    // 0825:   decode pg1_R2  IDATA   $CC         ; LDD (imm)
    // 0826:                                                 
    // 0827:   decode pg2_JTA LD      $CE         ; LDS (imm)
    // 0828:   decode pg2_R1  S       $CE         ; LDS (imm)
    // 0829:   decode pg2_R2  IDATA   $CE         ; LDS (imm)
    // 0830:                                                 
    // 0831:   decode pg1_JTA LD      $CE         ; LDU (imm)
    // 0832:   decode pg1_R1  U       $CE         ; LDU (imm)
    // 0833:   decode pg1_R2  IDATA   $CE         ; LDU (imm)
    // 0834:                                                 
    // 0835:   decode pg1_JTA LD      $8E         ; LDX (imm)
    // 0836:   decode pg1_R1  X       $8E         ; LDX (imm)
    // 0837:   decode pg1_R2  IDATA   $8E         ; LDX (imm)
    // 0838:                                                 
    // 0839:   decode pg2_JTA LD      $8E         ; LDY (imm)
    // 0840:   decode pg2_R1  Y       $8E         ; LDY (imm)
    // 0841:   decode pg2_R2  IDATA   $8E         ; LDY (imm)
    // 0842:                              
    // 0843:   decode pg1_JTB LD      $96 $A6 $B6 ; LDA (dir idx ext)
    // 0844:   decode pg1_R1  A       $96 $A6 $B6 ; LDA (dir idx ext)
    // 0845:   decode pg1_R2  DMEM_RD $96 $A6 $B6 ; LDA (dir idx ext)
    // 0846:                              
    // 0847:   decode pg1_JTB LD      $D6 $E6 $F6 ; LDB (dir idx ext)
    // 0848:   decode pg1_R1  B       $D6 $E6 $F6 ; LDB (dir idx ext)
    // 0849:   decode pg1_R2  DMEM_RD $D6 $E6 $F6 ; LDB (dir idx ext)
    // 0850:                              
    // 0851:   decode pg1_JTB LD      $DC $EC $FC ; LDD (dir idx ext)
    // 0852:   decode pg1_R1  D       $DC $EC $FC ; LDD (dir idx ext)
    // 0853:   decode pg1_R2  DMEM_RD $DC $EC $FC ; LDD (dir idx ext)
    // 0854:                              
    // 0855:   decode pg2_JTB LD      $DE $EE $FE ; LDS (dir idx ext)
    // 0856:   decode pg2_R1  S       $DE $EE $FE ; LDS (dir idx ext)
    // 0857:   decode pg2_R2  DMEM_RD $DE $EE $FE ; LDS (dir idx ext)
    // 0858:                              
    // 0859:   decode pg1_JTB LD      $DE $EE $FE ; LDU (dir idx ext)
    // 0860:   decode pg1_R1  U       $DE $EE $FE ; LDU (dir idx ext)
    // 0861:   decode pg1_R2  DMEM_RD $DE $EE $FE ; LDU (dir idx ext)
    // 0862:                              
    // 0863:   decode pg1_JTB LD      $9E $AE $BE ; LDX (dir idx ext)
    // 0864:   decode pg1_R1  X       $9E $AE $BE ; LDX (dir idx ext)
    // 0865:   decode pg1_R2  DMEM_RD $9E $AE $BE ; LDX (dir idx ext)
    // 0866:                              
    // 0867:   decode pg2_JTB LD      $9E $AE $BE ; LDY (dir idx ext)
    // 0868:   decode pg2_R1  Y       $9E $AE $BE ; LDY (dir idx ext)
    // 0869:   decode pg2_R2  DMEM_RD $9E $AE $BE ; LDY (dir idx ext)
    // 0870: 
    // 0871:   DATA_PASS_B     R2
    // 0872:   DATA_WRITE      R1
    // 0873: 
    // 0874:   SET_DATA_WIDTH  W_R1
    // 0875: 
    // 0876:   CCR_OP_W        OP_ooooXXXo
    // 0877: 
    // 0878:   JUMP_TABLE_A_NEXT_PC
    // 0879:   micro_op_end
    8'h1e: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0880: 
    // 0881: ; //////////////////////////////////////////// OR
    // 0882: ; //
    // 0883: OR:
    // 0884:   decode pg1_JTA OR      $8A         ; ORA (imm)
    // 0885:   decode pg1_R1  A       $8A         ; ORA (imm)
    // 0886:   decode pg1_R2  IDATA   $8A         ; ORA (imm)
    // 0887:                                                 
    // 0888:   decode pg1_JTA OR      $CA         ; ORB (imm)
    // 0889:   decode pg1_R1  B       $CA         ; ORB (imm)
    // 0890:   decode pg1_R2  IDATA   $CA         ; ORB (imm)
    // 0891:                              
    // 0892:   decode pg1_JTB OR      $9A $AA $BA ; ORA (dir idx ext)
    // 0893:   decode pg1_R1  A       $9A $AA $BA ; ORA (dir idx ext)
    // 0894:   decode pg1_R2  DMEM_RD $9A $AA $BA ; ORA (dir idx ext)
    // 0895:                              
    // 0896:   decode pg1_JTB OR      $DA $EA $FA ; ORB (dir idx ext)
    // 0897:   decode pg1_R1  B       $DA $EA $FA ; ORB (dir idx ext)
    // 0898:   decode pg1_R2  DMEM_RD $DA $EA $FA ; ORB (dir idx ext)
    // 0899: 
    // 0900:   DATA_OR         R1, R2
    // 0901:   DATA_WRITE      R1
    // 0902: 
    // 0903:   SET_DATA_WIDTH  W_R1
    // 0904: 
    // 0905:   CCR_OP_W        OP_ooooXXXo 
    // 0906: 
    // 0907:   JUMP_TABLE_A_NEXT_PC
    // 0908:   micro_op_end
    8'h1f: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h5;  // A_OR_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0909: 
    // 0910: ORCC:
    // 0911:   decode pg1_JTA ORCC  $1A ; ORCC (imm)
    // 0912:   decode pg1_R1  CCR   $1A ; ORCC (imm)
    // 0913:   decode pg1_R2  IDATA $1A ; ORCC (imm)
    // 0914: 
    // 0915:   DATA_OR         R1, R2   
    // 0916:   DATA_WRITE      R1
    // 0917: 
    // 0918:   SET_DATA_WIDTH  W_R1
    // 0919: 
    // 0920:   CCR_OP_W        OP_XXXXXXXX ; INFO: Never in a JTA micro-op!
    // 0921: 
    // 0922:   JUMP            GO_NEW_PC
    // 0923:   micro_op_end
    8'h20: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h30;  // GO_NEW_PC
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


    // 0924: 
    // 0925: ; //////////////////////////////////////////// SBC
    // 0926: ; //
    // 0927: SBC:
    // 0928:   decode pg1_JTA SBC     $82         ; SBCA (imm)
    // 0929:   decode pg1_R1  A       $82         ; SBCA (imm)
    // 0930:   decode pg1_R2  IDATA   $82         ; SBCA (imm)
    // 0931:                                                 
    // 0932:   decode pg1_JTA SBC     $C2         ; SBCB (imm)
    // 0933:   decode pg1_R1  B       $C2         ; SBCB (imm)
    // 0934:   decode pg1_R2  IDATA   $C2         ; SBCB (imm)
    // 0935:                              
    // 0936:   decode pg1_JTB SBC     $92 $A2 $B2 ; SBCA (dir idx ext)
    // 0937:   decode pg1_R1  A       $92 $A2 $B2 ; SBCA (dir idx ext)
    // 0938:   decode pg1_R2  DMEM_RD $92 $A2 $B2 ; SBCA (dir idx ext)
    // 0939:                                                      
    // 0940:   decode pg1_JTB SBC     $D2 $E2 $F2 ; SBCB (dir idx ext)
    // 0941:   decode pg1_R1  B       $D2 $E2 $F2 ; SBCB (dir idx ext)
    // 0942:   decode pg1_R2  DMEM_RD $D2 $E2 $F2 ; SBCB (dir idx ext)
    // 0943: 
    // 0944:   DATA_SUBC       R1, R2
    // 0945:   DATA_WRITE      R1
    // 0946: 
    // 0947:   SET_DATA_WIDTH  W_R1
    // 0948: 
    // 0949:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 0950: 
    // 0951:   JUMP_TABLE_A_NEXT_PC
    // 0952:   micro_op_end
    8'h21: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h2;  // CARRY_BIT
    end


    // 0953: 
    // 0954: ; //////////////////////////////////////////// SUB
    // 0955: ; //
    // 0956: SUB:
    // 0957:   decode pg1_JTA SUB     $80         ; SUBA (imm)
    // 0958:   decode pg1_R1  A       $80         ; SUBA (imm)
    // 0959:   decode pg1_R2  IDATA   $80         ; SUBA (imm)
    // 0960:                                                 
    // 0961:   decode pg1_JTA SUB     $C0         ; SUBB (imm)
    // 0962:   decode pg1_R1  B       $C0         ; SUBB (imm)
    // 0963:   decode pg1_R2  IDATA   $C0         ; SUBB (imm)
    // 0964:                                                 
    // 0965:   decode pg1_JTA SUB     $83         ; SUBD (imm)
    // 0966:   decode pg1_R1  D       $83         ; SUBD (imm)
    // 0967:   decode pg1_R2  IDATA   $83         ; SUBD (imm)
    // 0968:                              
    // 0969:   decode pg1_JTB SUB     $90 $A0 $B0 ; SUBA (dir idx ext)
    // 0970:   decode pg1_R1  A       $90 $A0 $B0 ; SUBA (dir idx ext)
    // 0971:   decode pg1_R2  DMEM_RD $90 $A0 $B0 ; SUBA (dir idx ext)
    // 0972:                                                       
    // 0973:   decode pg1_JTB SUB     $D0 $E0 $F0 ; SUBB (dir idx ext)
    // 0974:   decode pg1_R1  B       $D0 $E0 $F0 ; SUBB (dir idx ext)
    // 0975:   decode pg1_R2  DMEM_RD $D0 $E0 $F0 ; SUBB (dir idx ext)
    // 0976:                                                       
    // 0977:   decode pg1_JTB SUB     $93 $A3 $B3 ; SUBD (dir idx ext)
    // 0978:   decode pg1_R1  D       $93 $A3 $B3 ; SUBD (dir idx ext)
    // 0979:   decode pg1_R2  DMEM_RD $93 $A3 $B3 ; SUBD (dir idx ext)
    // 0980: 
    // 0981:   DATA_SUB        R1, R2
    // 0982:   DATA_WRITE      R1
    // 0983: 
    // 0984:   SET_DATA_WIDTH  W_R1
    // 0985: 
    // 0986:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected (8-bit)
    // 0987: 
    // 0988:   JUMP_TABLE_A_NEXT_PC
    // 0989:   micro_op_end
    8'h22: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0990: 
    // 0991: 
    // 0992: ; //
    // 0993: ; ////////////////////////////////////////////////////////////////////////////
    // 0994: 
    // 0995: 
    // 0996: ; ////////////////////////////////////////////////////////////////////////////
    // 0997: ;                        STORE INSTRUCTIONS
    // 0998: ; ////////////////////////////////////////////////////////////////////////////
    // 0999: ; //
    // 1000: 
    // 1001: ; //////////////////////////////////////////// ST
    // 1002: ; //
    // 1003: ST:
    // 1004:   decode pg1_JTA ST    $97 $B7 ; STA (dir ext)
    // 1005:   decode pg1_R1  A     $97 $B7 ; STA (dir ext)
    // 1006:   decode pg1_AR  IDATA $97 $B7 ; STA (dir ext)
    // 1007:                            
    // 1008:   decode pg1_JTA ST    $D7 $F7 ; STB (dir ext)
    // 1009:   decode pg1_R1  B     $D7 $F7 ; STB (dir ext)
    // 1010:   decode pg1_AR  IDATA $D7 $F7 ; STB (dir ext)
    // 1011:                            
    // 1012:   decode pg1_JTA ST    $DD $FD ; STD (dir ext)
    // 1013:   decode pg1_R1  D     $DD $FD ; STD (dir ext)
    // 1014:   decode pg1_AR  IDATA $DD $FD ; STD (dir ext)
    // 1015:                            
    // 1016:   decode pg2_JTA ST    $DF $FF ; STS (dir ext)
    // 1017:   decode pg2_R1  S     $DF $FF ; STS (dir ext)
    // 1018:   decode pg2_AR  IDATA $DF $FF ; STS (dir ext)
    // 1019:                            
    // 1020:   decode pg1_JTA ST    $DF $FF ; STU (dir ext)
    // 1021:   decode pg1_R1  U     $DF $FF ; STU (dir ext)
    // 1022:   decode pg1_AR  IDATA $DF $FF ; STU (dir ext)
    // 1023:                            
    // 1024:   decode pg1_JTA ST    $9F $BF ; STX (dir ext)
    // 1025:   decode pg1_R1  X     $9F $BF ; STX (dir ext)
    // 1026:   decode pg1_AR  IDATA $9F $BF ; STX (dir ext)
    // 1027:                            
    // 1028:   decode pg2_JTA ST    $9F $BF ; STY (dir ext)
    // 1029:   decode pg2_R1  Y     $9F $BF ; STY (dir ext)
    // 1030:   decode pg2_AR  IDATA $9F $BF ; STY (dir ext)
    // 1031:                            
    // 1032:   decode pg1_JTB ST    $A7     ; STA (idx)
    // 1033:   decode pg1_R1  A     $A7     ; STA (idx)
    // 1034:   decode pg1_AR  EA    $A7     ; STA (idx)
    // 1035:                                    
    // 1036:   decode pg1_JTB ST    $E7     ; STB (idx)
    // 1037:   decode pg1_R1  B     $E7     ; STB (idx)
    // 1038:   decode pg1_AR  EA    $E7     ; STB (idx)
    // 1039:                                    
    // 1040:   decode pg1_JTB ST    $ED     ; STD (idx)
    // 1041:   decode pg1_R1  D     $ED     ; STD (idx)
    // 1042:   decode pg1_AR  EA    $ED     ; STD (idx)
    // 1043:                                    
    // 1044:   decode pg2_JTB ST    $EF     ; STS (idx)
    // 1045:   decode pg2_R1  S     $EF     ; STS (idx)
    // 1046:   decode pg2_AR  EA    $EF     ; STS (idx)
    // 1047:                                    
    // 1048:   decode pg1_JTB ST    $EF     ; STU (idx)
    // 1049:   decode pg1_R1  U     $EF     ; STU (idx)
    // 1050:   decode pg1_AR  EA    $EF     ; STU (idx)
    // 1051:                                    
    // 1052:   decode pg1_JTB ST    $AF     ; STX (idx)
    // 1053:   decode pg1_R1  X     $AF     ; STX (idx)
    // 1054:   decode pg1_AR  EA    $AF     ; STX (idx)
    // 1055:                                    
    // 1056:   decode pg2_JTB ST    $AF     ; STY (idx)
    // 1057:   decode pg2_R1  Y     $AF     ; STY (idx)
    // 1058:   decode pg2_AR  EA    $AF     ; STY (idx)
    // 1059: 
    // 1060:   DATA_PASS_A     R1
    // 1061: 
    // 1062:   SET_DATA_WIDTH  W_R1
    // 1063: 
    // 1064:   CCR_OP_W        OP_ooooXXXo
    // 1065: 
    // 1066:   ADDR_PASS       AR
    // 1067:   DMEM_STORE_W
    // 1068: 
    // 1069:   JUMP_TABLE_A_NEXT_PC
    // 1070:   micro_op_end
    8'h23: begin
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


    // 1071: 
    // 1072: ; //
    // 1073: ; ////////////////////////////////////////////////////////////////////////////
    // 1074: 
    // 1075: 
    // 1076: ; ////////////////////////////////////////////////////////////////////////////
    // 1077: ;                   MODIFY MEMORY OR ACCUMULATOR INSTRUCTIONS
    // 1078: ; ////////////////////////////////////////////////////////////////////////////
    // 1079: ; //
    // 1080: 
    // 1081: ; //////////////////////////////////////////// ASL LSL
    // 1082: ; //
    // 1083: ASL_LSL:
    // 1084:   decode pg1_JTA ASL_LSL $48         ; ASLA LSLA (inh)
    // 1085:   decode pg1_R1  A       $48         ; ASLA LSLA (inh)
    // 1086:                                         
    // 1087:   decode pg1_JTA ASL_LSL $58         ; ASLB LSLB (inh)
    // 1088:   decode pg1_R1  B       $58         ; ASLB LSLB (inh)
    // 1089:                              
    // 1090:   decode pg1_JTB ASL_LSL $08 $68 $78 ; ASL LSL (dir idx ext)
    // 1091:   decode pg1_R1  DMEM_RD $08 $68 $78 ; ASL LSL (dir idx ext)
    // 1092: 
    // 1093:   DATA_LSHIFT_W   R1, ZERO_BIT
    // 1094:   DATA_WRITE      R1
    // 1095: 
    // 1096:   SET_DATA_WIDTH  W_R1
    // 1097: 
    // 1098:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 1099: 
    // 1100:   ADDR_PASS       EA
    // 1101:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1102: 
    // 1103:   JUMP_TABLE_A_NEXT_PC
    // 1104:   micro_op_end
    8'h24: begin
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


    // 1105: 
    // 1106: ; //////////////////////////////////////////// ASR
    // 1107: ; //
    // 1108: ASR:
    // 1109:   decode pg1_JTA ASR     $47         ; ASRA (inh)
    // 1110:   decode pg1_R1  A       $47         ; ASRA (inh)
    // 1111:                                          
    // 1112:   decode pg1_JTA ASR     $57         ; ASRB (inh)
    // 1113:   decode pg1_R1  B       $57         ; ASRB (inh)
    // 1114:                              
    // 1115:   decode pg1_JTB ASR     $07 $67 $77 ; ASR (dir idx ext)
    // 1116:   decode pg1_R1  DMEM_RD $07 $67 $77 ; ASR (dir idx ext)
    // 1117: 
    // 1118:   DATA_RSHIFT_W   SIGN_BIT, R1
    // 1119:   DATA_WRITE      R1
    // 1120: 
    // 1121:   SET_DATA_WIDTH  W_R1
    // 1122: 
    // 1123:   CCR_OP_W        OP_ooooXXoX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 1124: 
    // 1125:   ADDR_PASS       EA
    // 1126:   DMEM_STORE_W  ; Disabled for inherent addressing modes
    // 1127: 
    // 1128:   JUMP_TABLE_A_NEXT_PC
    // 1129:   micro_op_end
    8'h25: begin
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


    // 1130: 
    // 1131: ; //////////////////////////////////////////// CLR
    // 1132: ; //
    // 1133: ; // This is a little different than other memory modify
    // 1134: ; // instructions. It does not load the memory first like
    // 1135: ; // the 6809. It just writes a zero to be more efficient
    // 1136: CLR:
    // 1137: 
    // 1138:   decode pg1_JTA CLR     $4F     ; CLRA (inh)
    // 1139:   decode pg1_R1  A       $4F     ; CLRA (inh)
    // 1140:                                      
    // 1141:   decode pg1_JTA CLR     $5F     ; CLRB (inh)
    // 1142:   decode pg1_R1  B       $5F     ; CLRB (inh)
    // 1143:                            
    // 1144:   decode pg1_JTA CLR     $0F $7F ; CLR (dir ext)
    // 1145:   decode pg1_R1  DMEM_RD $0F $7F ; CLR (dir ext) sets 8bit width
    // 1146:   decode pg1_AR  IDATA   $0F $7F ; CLR (dir ext)
    // 1147:                            
    // 1148:   decode pg1_JTB CLR     $6F     ; CLR (idx)
    // 1149:   decode pg1_R1  DMEM_RD $6F     ; CLR (idx) sets 8bit width
    // 1150:   decode pg1_AR  EA      $6F     ; CLR (idx)
    // 1151: 
    // 1152:   DATA_PASS_B     ZERO 
    // 1153:   DATA_WRITE      R1
    // 1154: 
    // 1155:   SET_DATA_WIDTH  W_R1
    // 1156: 
    // 1157:   CCR_OP_W        OP_ooooXXXX
    // 1158: 
    // 1159:   ADDR_PASS       AR
    // 1160:   DMEM_STORE_W  ; Disabled for inherent addressing modes
    // 1161: 
    // 1162:   JUMP_TABLE_A_NEXT_PC
    // 1163:   micro_op_end
    8'h26: begin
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


    // 1164: 
    // 1165: ; //////////////////////////////////////////// COM
    // 1166: ; //
    // 1167: COM:
    // 1168:   decode pg1_JTA COM     $43         ; COMA (inh)
    // 1169:   decode pg1_R1  A       $43         ; COMA (inh)
    // 1170:   decode pg1_R2  A       $43         ; COMA (inh)
    // 1171:                                          
    // 1172:   decode pg1_JTA COM     $53         ; COMB (inh)
    // 1173:   decode pg1_R1  B       $53         ; COMB (inh)
    // 1174:   decode pg1_R2  B       $53         ; COMB (inh)
    // 1175:                              
    // 1176:   decode pg1_JTB COM     $03 $63 $73 ; COM (dir idx ext)
    // 1177:   decode pg1_R1  DMEM_RD $03 $63 $73 ; COM (dir idx ext) sets 8bit width
    // 1178:   decode pg1_R2  DMEM_RD $03 $63 $73 ; COM (dir idx ext)
    // 1179: 
    // 1180:   DATA_INVERT_B   R2
    // 1181:   DATA_WRITE      R1
    // 1182: 
    // 1183:   SET_DATA_WIDTH  W_R1
    // 1184: 
    // 1185:   CCR_OP_W        OP_ooooXXXX ; INFO Carry should be set to 1 for 6800 compatibility
    // 1186: 
    // 1187:   ADDR_PASS       EA
    // 1188:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1189: 
    // 1190:   JUMP_TABLE_A_NEXT_PC
    // 1191:   micro_op_end
    8'h27: begin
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


    // 1192: 
    // 1193: ; //////////////////////////////////////////// DEC
    // 1194: ; //
    // 1195: DEC:
    // 1196:   decode pg1_JTA DEC     $4A         ; DECA (inh)
    // 1197:   decode pg1_R1  A       $4A         ; DECA (inh)
    // 1198:                                          
    // 1199:   decode pg1_JTA DEC     $5A         ; DECB (inh)
    // 1200:   decode pg1_R1  B       $5A         ; DECB (inh)
    // 1201:                              
    // 1202:   decode pg1_JTB DEC     $0A $6A $7A ; DEC (dir idx ext)
    // 1203:   decode pg1_R1  DMEM_RD $0A $6A $7A ; DEC (dir idx ext)
    // 1204: 
    // 1205:   DATA_DEC        R1
    // 1206:   DATA_WRITE      R1
    // 1207: 
    // 1208:   SET_DATA_WIDTH  W_R1
    // 1209:   
    // 1210:   CCR_OP_W        OP_ooooXXXo
    // 1211: 
    // 1212:   ADDR_PASS       EA
    // 1213:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1214: 
    // 1215:   JUMP_TABLE_A_NEXT_PC
    // 1216:   micro_op_end
    8'h28: begin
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


    // 1217: 
    // 1218: ; //////////////////////////////////////////// INC
    // 1219: ; //
    // 1220: INC:
    // 1221:   decode pg1_JTA INC     $4C         ; INCA (inh)
    // 1222:   decode pg1_R1  A       $4C         ; INCA (inh)
    // 1223:                                          
    // 1224:   decode pg1_JTA INC     $5C         ; INCB (inh)
    // 1225:   decode pg1_R1  B       $5C         ; INCB (inh)
    // 1226:                              
    // 1227:   decode pg1_JTB INC     $0C $6C $7C ; INC (dir idx ext)
    // 1228:   decode pg1_R1  DMEM_RD $0C $6C $7C ; INC (dir idx ext)
    // 1229: 
    // 1230:   DATA_INC        R1
    // 1231:   DATA_WRITE      R1
    // 1232: 
    // 1233:   SET_DATA_WIDTH  W_R1
    // 1234: 
    // 1235:   CCR_OP_W        OP_ooooXXXo
    // 1236: 
    // 1237:   ADDR_PASS       EA
    // 1238:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1239: 
    // 1240:   JUMP_TABLE_A_NEXT_PC
    // 1241:   micro_op_end
    8'h29: begin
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


    // 1242: 
    // 1243: ; //////////////////////////////////////////// LSR
    // 1244: ; //
    // 1245: LSR:
    // 1246:   decode pg1_JTA LSR     $44         ; LSRA (inh)
    // 1247:   decode pg1_R1  A       $44         ; LSRA (inh)
    // 1248:                                          
    // 1249:   decode pg1_JTA LSR     $54         ; LSRB (inh)
    // 1250:   decode pg1_R1  B       $54         ; LSRB (inh)
    // 1251:                              
    // 1252:   decode pg1_JTB LSR     $04 $64 $74 ; LSR (dir idx ext)
    // 1253:   decode pg1_R1  DMEM_RD $04 $64 $74 ; LSR (dir idx ext)
    // 1254: 
    // 1255:   DATA_RSHIFT_W   ZERO_BIT, R1
    // 1256:   DATA_WRITE      R1
    // 1257: 
    // 1258:   SET_DATA_WIDTH  W_R1
    // 1259: 
    // 1260:   CCR_OP_W        OP_ooooXXoX
    // 1261: 
    // 1262:   ADDR_PASS       EA
    // 1263:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1264: 
    // 1265:   JUMP_TABLE_A_NEXT_PC
    // 1266:   micro_op_end
    8'h2a: begin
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


    // 1267: 
    // 1268: ; //////////////////////////////////////////// NEG
    // 1269: ; //
    // 1270: NEG:
    // 1271:   decode pg1_JTA NEG     $40         ; NEGA (inh)
    // 1272:   decode pg1_R1  A       $40         ; NEGA (inh)
    // 1273:   decode pg1_R2  A       $40         ; NEGA (inh)
    // 1274:                                          
    // 1275:   decode pg1_JTA NEG     $50         ; NEGB (inh)
    // 1276:   decode pg1_R1  B       $50         ; NEGB (inh)
    // 1277:   decode pg1_R2  B       $50         ; NEGB (inh)
    // 1278:                                          
    // 1279:   decode pg1_JTB NEG     $00 $60 $70 ; NEG (dir idx ext)
    // 1280:   decode pg1_R1  DMEM_RD $00 $60 $70 ; NEG (dir idx ext) sets 8bit width
    // 1281:   decode pg1_R2  DMEM_RD $00 $60 $70 ; NEG (dir idx ext)
    // 1282: 
    // 1283:   DATA_SUB        ZERO, R2
    // 1284:   DATA_WRITE      R1
    // 1285: 
    // 1286:   SET_DATA_WIDTH  W_R1
    // 1287: 
    // 1288:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 1289: 
    // 1290:   ADDR_PASS       EA
    // 1291:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1292: 
    // 1293:   JUMP_TABLE_A_NEXT_PC
    // 1294:   micro_op_end
    8'h2b: begin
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


    // 1295: 
    // 1296: ; //////////////////////////////////////////// ROL
    // 1297: ; //
    // 1298: ROL:
    // 1299:   decode pg1_JTA ROL     $49         ; ROLA (inh)
    // 1300:   decode pg1_R1  A       $49         ; ROLA (inh)
    // 1301:                                          
    // 1302:   decode pg1_JTA ROL     $59         ; ROLB (inh)
    // 1303:   decode pg1_R1  B       $59         ; ROLB (inh)
    // 1304:                                          
    // 1305:   decode pg1_JTB ROL     $09 $69 $79 ; ROL (dir idx ext)
    // 1306:   decode pg1_R1  DMEM_RD $09 $69 $79 ; ROL (dir idx ext)
    // 1307: 
    // 1308:   DATA_LSHIFT_W   R1, CARRY_BIT
    // 1309:   DATA_WRITE      R1
    // 1310: 
    // 1311:   SET_DATA_WIDTH  W_R1
    // 1312: 
    // 1313:   CCR_OP_W        OP_ooooXXXX
    // 1314: 
    // 1315:   ADDR_PASS       EA
    // 1316:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1317: 
    // 1318:   JUMP_TABLE_A_NEXT_PC
    // 1319:   micro_op_end
    8'h2c: begin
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


    // 1320: 
    // 1321: ; //////////////////////////////////////////// ROR
    // 1322: ; //
    // 1323: ROR:
    // 1324:   decode pg1_JTA ROR     $46         ; RORA (inh)
    // 1325:   decode pg1_R1  A       $46         ; RORA (inh)
    // 1326:                                                    
    // 1327:   decode pg1_JTA ROR     $56         ; RORB (inh)
    // 1328:   decode pg1_R1  B       $56         ; RORB (inh)
    // 1329:                              
    // 1330:   decode pg1_JTB ROR     $06 $66 $76 ; ROR (dir idx ext)
    // 1331:   decode pg1_R1  DMEM_RD $06 $66 $76 ; ROR (dir idx ext)
    // 1332: 
    // 1333:   DATA_RSHIFT_W   CARRY_BIT, R1
    // 1334:   DATA_WRITE      R1
    // 1335: 
    // 1336:   SET_DATA_WIDTH  W_R1
    // 1337: 
    // 1338:   CCR_OP_W        OP_ooooXXoX
    // 1339: 
    // 1340:   ADDR_PASS       EA
    // 1341:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1342: 
    // 1343:   JUMP_TABLE_A_NEXT_PC
    // 1344:   micro_op_end
    8'h2d: begin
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


    // 1345: 
    // 1346: ; //////////////////////////////////////////// TST
    // 1347: ; //
    // 1348: TST:
    // 1349:   decode pg1_JTA TST     $4D         ; TSTA (inh)
    // 1350:   decode pg1_R1  A       $4D         ; TSTA (inh)
    // 1351:                                          
    // 1352:   decode pg1_JTA TST     $5D         ; TSTB (inh)
    // 1353:   decode pg1_R1  B       $5D         ; TSTB (inh)
    // 1354:                              
    // 1355:   decode pg1_JTB TST     $0D $6D $7D ; TST (dir idx ext)
    // 1356:   decode pg1_R1  DMEM_RD $0D $6D $7D ; TST (dir idx ext)
    // 1357: 
    // 1358:   DATA_PASS_A     R1 ; Pass A, B or DMEM
    // 1359: 
    // 1360:   SET_DATA_WIDTH  W_R1
    // 1361: 
    // 1362:   CCR_OP_W        OP_ooooXXXo
    // 1363: 
    // 1364:   JUMP_TABLE_A_NEXT_PC
    // 1365:   micro_op_end
    8'h2e: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 1366: 
    // 1367: ; //
    // 1368: ; ////////////////////////////////////////////////////////////////////////////
    // 1369: 
    // 1370: 
    // 1371: 
    // 1372: ; ////////////////////////////////////////////////////////////////////////////
    // 1373: ;                        JUMP & BRANCH INSTRUCTIONS
    // 1374: ; ////////////////////////////////////////////////////////////////////////////
    // 1375: ; //
    // 1376: 
    // 1377: ; //////////////////////////////////////////// BRANCH
    // 1378: ; //
    // 1379: BRANCH:
    // 1380:   decode pg1_JTA BRANCH $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1381:   decode pg1_JTB JMP    $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1382:   decode pg1_R1  PC     $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1383:   decode pg1_R2  EA     $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1384:                                             
    // 1385:   decode pg1_JTA BRANCH $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1386:   decode pg1_JTB JMP    $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1387:   decode pg1_R1  PC     $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1388:   decode pg1_R2  EA     $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1389:                                             
    // 1390:   decode pg1_JTA BRANCH $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1391:   decode pg1_JTB JMP    $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1392:   decode pg1_R1  PC     $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1393:   decode pg1_R2  EA     $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1394:                                             
    // 1395:   decode pg1_JTA BRANCH $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1396:   decode pg1_JTB JMP    $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1397:   decode pg1_R1  PC     $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1398:   decode pg1_R2  EA     $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1399:                                             
    // 1400:   decode pg1_JTA BRANCH $16             ; LBRA On page 1!
    // 1401:   decode pg1_JTB JMP    $16             ; LBRA
    // 1402:   decode pg1_R1  PC     $16             ; LBRA 
    // 1403:   decode pg1_R2  EA     $16             ; LBRA 
    // 1404:                 
    // 1405:   decode pg1_JTA BRANCH $8D $17         ; BSR LBSR // FIXME could do this without JUMP_TABLE_A
    // 1406:   decode pg1_JTB JSR    $8D $17         ; BSR LBSR // FIXME check if smaller area
    // 1407:   decode pg1_R1  PC     $8D $17         ; BSR LBSR
    // 1408:   decode pg1_R2  EA     $8D $17         ; BSR LBSR
    // 1409:   decode pg1_AR  S      $8D $17         ; BSR LBSR
    // 1410:                             
    // 1411: ; Another LBRA hidden on Page 2!
    // 1412:   decode pg2_JTA BRANCH $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1413:   decode pg2_JTB JMP    $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1414:   decode pg2_R1  PC     $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1415:   decode pg2_R2  EA     $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1416:                                                                   
    // 1417:   decode pg2_JTA BRANCH $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1418:   decode pg2_JTB JMP    $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1419:   decode pg2_R1  PC     $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1420:   decode pg2_R2  EA     $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1421:                                                                   
    // 1422:   decode pg2_JTA BRANCH $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1423:   decode pg2_JTB JMP    $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1424:   decode pg2_R1  PC     $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1425:   decode pg2_R2  EA     $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1426:                                                                   
    // 1427:   decode pg2_JTA BRANCH $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1428:   decode pg2_JTB JMP    $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1429:   decode pg2_R1  PC     $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1430:   decode pg2_R2  EA     $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1431: 
    // 1432:   DATA_ADD        R1, IDATA ; PC + signed offset
    // 1433:   DATA_WRITE      EA
    // 1434: 
    // 1435:   SET_DATA_WIDTH  W_R1
    // 1436: 
    // 1437:   IF              BRANCH_COND ; only valid in a JTA word
    // 1438:   BRANCH_TABLE_B
    // 1439:   micro_op_end
    8'h2f: begin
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


    // 1440: 
    // 1441: ; //////////////////////////////////////////// NOP
    // 1442: ; //
    // 1443: ; Fall through ^^^
    // 1444: NOP:
    // 1445: GO_NEW_PC:
    // 1446:   decode pg1_JTA NOP $12 ; NOP(inh)
    // 1447: 
    // 1448:   JUMP_TABLE_A_NEXT_PC
    // 1449:   micro_op_end
    8'h30: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
    end


    // 1450: 
    // 1451: ; //////////////////////////////////////////// JMP
    // 1452: ; //
    // 1453: JMP:
    // 1454:   decode pg1_JTA JMP   $0E $7E ; JMP (dir ext)
    // 1455:   decode pg1_R1  PC    $0E $7E ; JMP (dir ext)
    // 1456:   decode pg1_R2  IDATA $0E $7E ; JMP (dir ext)
    // 1457:                                    
    // 1458:   decode pg1_JTB JMP   $6E     ; JMP (idx)
    // 1459:   decode pg1_R1  PC    $6E     ; JMP (idx)
    // 1460:   decode pg1_R2  EA    $6E     ; JMP (idx)
    // 1461: 
    // 1462:   DATA_PASS_B     R2 ; IDATA or EA
    // 1463:   DATA_WRITE      R1 ; PC
    // 1464: 
    // 1465:   JUMP            GO_NEW_PC ; PC must be written before "JUMP_TABLE_A_NEXT_PC"
    // 1466:   micro_op_end
    8'h31: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h30;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 1467: 
    // 1468: 
    // 1469: ; ////////////////////////////////////////////////////////////////////////////
    // 1470: 
    // 1471: 
    // 1472: 
    // 1473: ; ////////////////////////////////////////////////////////////////////////////
    // 1474: ;                        STACK INSTRUCTIONS
    // 1475: ; ////////////////////////////////////////////////////////////////////////////
    // 1476: ; //
    // 1477: 
    // 1478: 
    // 1479: ; //////////////////////////////////////////// JSR
    // 1480: ; //
    // 1481: JSR:
    // 1482:   decode pg1_JTA JSR   $9D $BD ; JSR (dir ext)
    // 1483:   decode pg1_R1  PC    $9D $BD ; JSR (dir ext)
    // 1484:   decode pg1_R2  IDATA $9D $BD ; JSR (dir ext)
    // 1485:   decode pg1_AR  S     $9D $BD ; JSR (dir ext)
    // 1486:                                  
    // 1487:   decode pg1_JTB JSR   $AD     ; JSR (idx)
    // 1488:   decode pg1_R1  PC    $AD     ; JSR (idx)
    // 1489:   decode pg1_R2  EA    $AD     ; JSR (idx)
    // 1490:   decode pg1_AR  S     $AD     ; JSR (idx)
    // 1491: 
    // 1492:   DATA_PASS_A     R1 ; PC
    // 1493: 
    // 1494:   SET_DATA_WIDTH  W_R1
    // 1495: 
    // 1496:   STACK_PUSH      AR
    // 1497:   DMEM_STORE_W
    // 1498: 
    // 1499:   JUMP            JMP 
    // 1500:   micro_op_end
    8'h32: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h31;  // JMP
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


    // 1501: 
    // 1502: ; //////////////////////////////////////////// RTS
    // 1503: ; //
    // 1504: RTS:
    // 1505:   decode pg1_JTA RTS      $39 ; RTS
    // 1506:   decode pg1_R1  PC       $39 ; RTS
    // 1507:   decode pg1_R2  DMEM_RD  $39 ; RTS
    // 1508:   decode pg1_AR  S        $39 ; RTS
    // 1509: 
    // 1510:   SET_DATA_WIDTH  W_R1
    // 1511:   
    // 1512:   STACK_PULL      AR
    // 1513:   DMEM_LOAD_W
    // 1514:   
    // 1515:   JUMP            JMP
    // 1516:   micro_op_end
    8'h33: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h31;  // JMP
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1517: 
    // 1518: ; //////////////////////////////////////////// RTI
    // 1519: ; //
    // 1520: RTI:
    // 1521:   decode pg1_JTA RTI      $3B ; RTI
    // 1522:   decode pg1_R1  PC       $3B ; RTI
    // 1523:   decode pg1_R2  DMEM_RD  $3B ; RTI
    // 1524:   decode pg1_AR  S        $3B ; RTI
    // 1525:   
    // 1526:   STACK_PULL      ZERO  ; Prime the decode pipeline!
    // 1527:   micro_op_end
    8'h34: begin
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1528: 
    // 1529:   SET_DATA_WIDTH  W_STACK_REG
    // 1530:   
    // 1531:   STACK_PULL      AR
    // 1532:   DMEM_LOAD_W
    // 1533:   micro_op_end
    8'h35: begin
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1534: 
    // 1535: RTI_CCR:
    // 1536:   DATA_PASS_B     DMEM_RD
    // 1537:   DATA_WRITE      STACK_REG
    // 1538: 
    // 1539:   CCR_OP_W        OP_XXXXXXXX ; FIXME get rid of this requirement
    // 1540:   micro_op_end
    8'h36: begin
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'h0;  // STACK_REG
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 1541: 
    // 1542: RTI_TEST_E:
    // 1543:   IF_NOT          E_SET
    // 1544:   BRANCH          RTS
    // 1545:   micro_op_end
    8'h37: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h33;  // RTS
      CV_MICRO_SEQ_COND_SEL_O = 4'h4;  // E_SET
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 1546: 
    // 1547: RTI_PUL_ALL:
    // 1548:   SET_DATA_WIDTH  W_STACK_REG
    // 1549:   
    // 1550:   STACK_PULL      AR
    // 1551:   DMEM_LOAD_W
    // 1552:   
    // 1553:   JUMP            PUL_LOOP
    // 1554:   micro_op_end
    8'h38: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h3b;  // PUL_LOOP
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1555: 
    // 1556: 
    // 1557: ; //////////////////////////////////////////// PULS PULU
    // 1558: ; //
    // 1559: PUL:
    // 1560:   decode pg1_JTA PUL  $35 ; PULS
    // 1561:   decode pg1_AR  S    $35 ; PULS
    // 1562: 
    // 1563:   decode pg1_JTA PUL  $37 ; PULU
    // 1564:   decode pg1_AR  U    $37 ; PULU
    // 1565: 
    // 1566:   
    // 1567:   STACK_PULL      ZERO  ; Prime the decode pipeline!
    // 1568:   
    // 1569:   IF              STACK_DONE
    // 1570:   BRANCH          NOP
    // 1571:   micro_op_end
    8'h39: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h30;  // NOP
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1572:   
    // 1573:   SET_DATA_WIDTH  W_STACK_REG
    // 1574:   
    // 1575:   STACK_PULL      AR
    // 1576:   DMEM_LOAD_W
    // 1577:   
    // 1578:   IF              STACK_DONE
    // 1579:   BRANCH          PUL_DONE
    // 1580:   micro_op_end
    8'h3a: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h3c;  // PUL_DONE
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1581: 
    // 1582: PUL_LOOP:
    // 1583:   DATA_PASS_B     DMEM_RD
    // 1584:   DATA_WRITE      STACK_REG
    // 1585: 
    // 1586:   CCR_OP_W        OP_XXXXXXXX ; FIXME get rid of this requirement
    // 1587:   
    // 1588:   SET_DATA_WIDTH  W_STACK_REG
    // 1589: 
    // 1590:   STACK_PULL      AR
    // 1591:   DMEM_LOAD_W
    // 1592: 
    // 1593:   IF_NOT          STACK_DONE
    // 1594:   BRANCH          PUL_LOOP
    // 1595:   micro_op_end
    8'h3b: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h3b;  // PUL_LOOP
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


    // 1596: 
    // 1597: PUL_DONE:
    // 1598:   DATA_PASS_B     DMEM_RD
    // 1599:   DATA_WRITE      STACK_REG
    // 1600: 
    // 1601:   CCR_OP_W        OP_XXXXXXXX ; FIXME get rid of this requirement
    // 1602: 
    // 1603:   JUMP            GO_NEW_PC ; PC must be written before "JUMP_TABLE_A_NEXT_PC" FIXME?
    // 1604:   micro_op_end
    8'h3c: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h30;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'h0;  // STACK_REG
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 1605: 
    // 1606: 
    // 1607: ; //////////////////////////////////////////// PSHS PSHU
    // 1608: ; //
    // 1609: PSH:
    // 1610:   decode pg1_JTA PSH   $34 ; PSHS
    // 1611:   decode pg1_AR  S     $34 ; PSHS
    // 1612: 
    // 1613:   decode pg1_JTA PSH   $36 ; PSHU
    // 1614:   decode pg1_AR  U     $36 ; PSHU
    // 1615:   
    // 1616:   STACK_PUSH      ZERO  ; Prime the decode pipeline!
    // 1617: 
    // 1618:   IF              STACK_DONE
    // 1619:   BRANCH          NOP
    // 1620:   micro_op_end
    8'h3d: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h30;  // NOP
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_MICRO_SEQ_COND_INV_O = 1'h0;  // FALSE
      CV_STACK_OP_O = 2'h2;  // STACK_OP_PUSH
    end


    // 1621:   
    // 1622: PSH_LOOP:
    // 1623:   DATA_PASS_A     STACK_REG
    // 1624:   
    // 1625:   SET_DATA_WIDTH  W_STACK_REG
    // 1626: 
    // 1627:   STACK_PUSH      AR
    // 1628:   DMEM_STORE_W
    // 1629: 
    // 1630:   IF_NOT          STACK_DONE
    // 1631:   BRANCH          PSH_LOOP
    // 1632:   micro_op_end
    8'h3e: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h3e;  // PSH_LOOP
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


    // 1633: 
    // 1634:   JUMP_TABLE_A_NEXT_PC
    // 1635:   micro_op_end
    8'h3f: begin
      CV_MICRO_SEQ_OP_O = 2'h2;  // OP_JUMP_TABLE_A_NEXT_PC
    end


    // 1636: 
    // 1637: 
    // 1638: 
    // 1639: 
    // 1640: ; ////////////////////////////////////////////////////////////////////////////
    // 1641: 
    // 1642: 
    // 1643:   ORG  $FF
    // 1644: 
    // 1645: TRAP:
    // 1646: 
    // 1647:   JUMP            TRAP
    // 1648:   micro_op_end
    8'hff: begin
      CV_MICRO_SEQ_OP_O = 2'h0;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'hff;  // TRAP
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // FALSE
      CV_MICRO_SEQ_COND_INV_O = 1'h1;  // TRUE
    end


    // 1649: 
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
