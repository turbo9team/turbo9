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
  output reg [2:0] CV_MICRO_SEQ_OP_O,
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
  output reg [1:0] CV_DMEM_OP_O,
  output reg [1:0] CV_STACK_OP_O 
);


/////////////////////////////////////////////////////////////////////////////
//                                  MICROCODE
/////////////////////////////////////////////////////////////////////////////

always @* begin
  //
  // Control Logic Defaults
  CV_MICRO_SEQ_OP_O = 3'h0;  // OP_CONTINUE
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
  CV_MICRO_SEQ_COND_SEL_O = 4'h1;  // TRUE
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
    // 0038: ; vim syntax :set syn=asm68k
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
    // 0112:   JUMP            INTERRUPT_GO_VEC
    // 0113:   micro_op_end
    8'h00: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h2;  // INTERRUPT_GO_VEC
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_CCR_OP_O = 4'h6;  // OP_XOOOOOOO
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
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
    // 0123:   IF              STACK_NEXT
    // 0124:   JUMP            INTERRUPT_LOOP
    // 0125:   micro_op_end
    8'h01: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h1;  // INTERRUPT_LOOP
      CV_DATA_ALU_A_SEL_O = 4'h0;  // STACK_REG
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h3;  // STACK_NEXT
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
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h32;  // JMP
      CV_ADDR_ALU_REG_SEL_O = 4'he;  // IDATA
      CV_DATA_WIDTH_SEL_O = 3'h3;  // W_16
      CV_CCR_OP_O = 4'h7;  // OP_OXOXOOOO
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
      CV_MICRO_SEQ_OP_O = 3'h4;  // OP_JUMP_TABLE_B
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h6;  // IDATA
      CV_DATA_ALU_WR_SEL_O = 4'hc;  // EA
      CV_ADDR_ALU_REG_SEL_O = 4'he;  // IDATA
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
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
    // 0288:   IF              NOT_INDIRECT
    // 0289:   JUMP_TABLE_B
    // 0290:   micro_op_end
    8'h04: begin
      CV_MICRO_SEQ_OP_O = 3'h4;  // OP_JUMP_TABLE_B
      CV_ADDR_ALU_REG_SEL_O = 4'h0;  // INDEXED
      CV_DATA_WIDTH_SEL_O = 3'h1;  // W_R1_OR_IND
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // NOT_INDIRECT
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
      CV_MICRO_SEQ_OP_O = 3'h4;  // OP_JUMP_TABLE_B
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'hc;  // EA
      CV_ADDR_ALU_REG_SEL_O = 4'hd;  // DMEM_RD
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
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
    // 0335:   IF              NOT_INDIRECT
    // 0336:   JUMP_TABLE_B
    // 0337:   micro_op_end
    8'h06: begin
      CV_MICRO_SEQ_OP_O = 3'h4;  // OP_JUMP_TABLE_B
      CV_ADDR_ALU_REG_SEL_O = 4'h0;  // INDEXED
      CV_DATA_WIDTH_SEL_O = 3'h1;  // W_R1_OR_IND
      CV_MICRO_SEQ_COND_SEL_O = 4'h0;  // NOT_INDIRECT
    end


    // 0338: 
    // 0339: ST_INDIRECT:
    // 0340:   DATA_PASS_B     DMEM_RD
    // 0341:   DATA_WRITE      EA
    // 0342:   
    // 0343:   JUMP_TABLE_B
    // 0344:   micro_op_end
    8'h07: begin
      CV_MICRO_SEQ_OP_O = 3'h4;  // OP_JUMP_TABLE_B
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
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
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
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
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h31;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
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
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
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
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h4;  // EA
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h1;  // OP_OOOOOXOO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0427: 
    // 0428: ; //////////////////////////////////////////// NOP
    // 0429: ; //
    // 0430: ; // Prebytes are sent here if the execute stage has nothing
    // 0431: ; // else better to do. However, this is unnecessary given
    // 0432: ; // prebyte processing logic is contained in the decode stage
    // 0433: ; // and prebytes are decoded independently without delay if
    // 0434: ; // the execute stage is busy. It's called pipelining ;-)
    // 0435: ; //
    // 0436: NOP:
    // 0437:   decode pg1_JTA NOP $12 ; NOP(inh)
    // 0438:   decode pg1_JTA NOP $11 ; page3 (prebyte)
    // 0439:   decode pg1_JTA NOP $10 ; page2 (prebyte)
    // 0440: 
    // 0441:   JUMP_TABLE_A_NEXT_PC
    // 0442:   micro_op_end
    8'h0e: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
    end


    // 0443: 
    // 0444: ; //////////////////////////////////////////// EMUL EMULS IDIV EDIV EDIVS IDIVS FDIV
    // 0445: ; //
    // 0446: SAU16:
    // 0447:   decode pg1_JTA SAU16 $14 ; EMUL (inh)
    // 0448:   decode pg1_R2  Y     $14 ; EMUL (inh)
    // 0449:   decode pg1_R1  D     $14 ; EMUL (inh)
    // 0450: 
    // 0451:   decode pg1_JTA SAU16 $15 ; EMULS (inh)
    // 0452:   decode pg1_R2  Y     $15 ; EMULS (inh)
    // 0453:   decode pg1_R1  D     $15 ; EMULS (inh)
    // 0454: 
    // 0455:   decode pg1_JTA SAU16 $18 ; IDIV (inh)
    // 0456:   decode pg1_R2  D     $18 ; IDIV (inh)
    // 0457:   decode pg1_R1  X     $18 ; IDIV (inh)
    // 0458: 
    // 0459:   decode pg2_JTA SAU16 $14 ; EDIV (inh)
    // 0460:   decode pg2_R2  D     $14 ; EDIV (inh)
    // 0461:   decode pg2_R1  Y     $14 ; EDIV (inh)
    // 0462:  
    // 0463:   decode pg2_JTA SAU16 $15 ; EDIVS (inh)
    // 0464:   decode pg2_R2  D     $15 ; EDIVS (inh)
    // 0465:   decode pg2_R1  Y     $15 ; EDIVS (inh)
    // 0466:   
    // 0467:   decode pg2_JTA SAU16 $19 ; FDIV (inh)
    // 0468:   decode pg2_R2  D     $19 ; FDIV (inh)
    // 0469:   decode pg2_R1  X     $19 ; FDIV (inh)
    // 0470: 
    // 0471:   decode pg2_JTA SAU16 $18 ; IDIVS (inh)
    // 0472:   decode pg2_R2  D     $18 ; IDIVS (inh)
    // 0473:   decode pg2_R1  X     $18 ; IDIVS (inh)
    // 0474: 
    // 0475:   DATA_SAU_EN
    // 0476: 
    // 0477:   IF              SAU_NOT_DONE
    // 0478:   JUMP            SAU16
    // 0479:   micro_op_end
    8'h0f: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'hf;  // SAU16
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_MICRO_SEQ_COND_SEL_O = 4'h5;  // SAU_NOT_DONE
    end


    // 0480: 
    // 0481: SAU16_DONE:
    // 0482: 
    // 0483:   DATA_SAU_DONE
    // 0484:   DATA_WRITE      R2
    // 0485: 
    // 0486:   JUMP            SAU8_DONE
    // 0487:   micro_op_end
    8'h10: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h12;  // SAU8_DONE
      CV_DATA_ALU_WR_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_OP_O = 3'h7;  // SAU
    end


    // 0488: 
    // 0489: ; //////////////////////////////////////////// DAA MUL
    // 0490: ; //
    // 0491: SAU8:
    // 0492:   decode pg1_JTA SAU8 $19 ; DAA (inh)
    // 0493:   decode pg1_R1  D    $19 ; DAA (inh)
    // 0494: 
    // 0495:   decode pg1_JTA SAU8 $3D ; MUL (inh)
    // 0496:   decode pg1_R1  D    $3D ; MUL (inh)
    // 0497: 
    // 0498:   DATA_SAU_EN
    // 0499: 
    // 0500:   IF              SAU_NOT_DONE
    // 0501:   JUMP            SAU8
    // 0502:   micro_op_end
    8'h11: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h11;  // SAU8
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_MICRO_SEQ_COND_SEL_O = 4'h5;  // SAU_NOT_DONE
    end


    // 0503: 
    // 0504: SAU8_DONE:
    // 0505: 
    // 0506:   DATA_SAU_DONE
    // 0507:   DATA_WRITE      R1
    // 0508: 
    // 0509:   CCR_OP_W        OP_ooooXXXX ; SAU masks correct bits
    // 0510: 
    // 0511:   JUMP_TABLE_A_NEXT_PC
    // 0512:   micro_op_end
    8'h12: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h7;  // SAU
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
    end


    // 0513: 
    // 0514: ; //////////////////////////////////////////// SEX (in 1 micro-cycle!)
    // 0515: ; //
    // 0516: SEX:
    // 0517:   decode pg1_JTA SEX  $1D ; SEX(inh)
    // 0518:   decode pg1_R1  D    $1D ; SEX(inh)
    // 0519:   decode pg1_R2  SEXB $1D ; SEX(inh)
    // 0520: 
    // 0521:   DATA_PASS_B     R2
    // 0522:   DATA_WRITE      R1
    // 0523:   
    // 0524:   SET_DATA_WIDTH  W_R1
    // 0525: 
    // 0526:   CCR_OP_W        OP_ooooXXXo ; INFO Prog Man says V unaffected, datasheet says v=0
    // 0527: 
    // 0528:   JUMP_TABLE_A_NEXT_PC
    // 0529:   micro_op_end
    8'h13: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0530: 
    // 0531: ; //////////////////////////////////////////// CPY
    // 0532: ; //
    // 0533: CPY:
    // 0534:   decode pg2_JTA CPY $1F ; CPY (inh)
    // 0535: ; R1 = postbyte[7:0] $1F ; CPY (inh)
    // 0536: ; R2 = postbyte[3:0] $1F ; CPY (inh)
    // 0537: 
    // 0538: ; TODO INFO: could combine this state with SAU states
    // 0539: 
    // 0540:   DATA_SAU_EN ; initalize byte counter from D register
    // 0541:   micro_op_end
    8'h14: begin
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
    end


    // 0542:   
    // 0543: CPY_LOOP:
    // 0544:   DATA_SAU_EN ; enable byte counter
    // 0545: 
    // 0546:   SET_DATA_WIDTH  W_8
    // 0547: 
    // 0548:   ADDR_PASS       RR1_WR2
    // 0549:   DMEM_LOAD_W
    // 0550: 
    // 0551:   IF              SAU_DONE
    // 0552:   JUMP            GO_NEW_PC
    // 0553:   micro_op_end
    8'h15: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h31;  // GO_NEW_PC
      CV_ADDR_ALU_REG_SEL_O = 4'h4;  // RR1_WR2
      CV_DATA_WIDTH_SEL_O = 3'h4;  // W_8
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_MICRO_SEQ_COND_SEL_O = 4'h4;  // SAU_DONE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
    end


    // 0554:   
    // 0555:   DATA_SAU_EN ; enable byte counter
    // 0556: 
    // 0557:   SET_DATA_WIDTH  W_8
    // 0558: 
    // 0559:   DATA_PASS_B     DMEM_RD
    // 0560: 
    // 0561:   ADDR_PASS       RR1_WR2
    // 0562:   DMEM_STORE_W
    // 0563: 
    // 0564:   JUMP            CPY_LOOP
    // 0565:   micro_op_end
    8'h16: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h15;  // CPY_LOOP
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_ADDR_ALU_REG_SEL_O = 4'h4;  // RR1_WR2
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h4;  // W_8
      CV_DATA_ALU_SAU_EN_O = 1'h1;  // TRUE
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 0566: 
    // 0567: 
    // 0568: 
    // 0569: ; //////////////////////////////////////////// TFR
    // 0570: ; //
    // 0571: TFR:
    // 0572:   decode pg1_JTA TFR $1F ; TFR(inh)
    // 0573: ; R1 = postbyte[7:0] $1F ; TFR(inh)
    // 0574: ; R2 = postbyte[3:0] $1F ; TFR(inh)
    // 0575: 
    // 0576:   DATA_PASS_A     R1
    // 0577:   DATA_WRITE      R2
    // 0578: 
    // 0579:   CCR_OP_W        OP_XXXXXXXX ; Just in case CCR is destination
    // 0580: 
    // 0581:   JUMP            GO_NEW_PC ; Just in case PC is destination
    // 0582:   micro_op_end
    8'h17: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h31;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_WR_SEL_O = 4'h4;  // R2
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0583: 
    // 0584: ; //
    // 0585: ; ////////////////////////////////////////////////////////////////////////////
    // 0586: 
    // 0587: 
    // 0588: ; ////////////////////////////////////////////////////////////////////////////
    // 0589: ;                        LOAD TYPE INSTRUCTIONS
    // 0590: ; ////////////////////////////////////////////////////////////////////////////
    // 0591: 
    // 0592: ; //////////////////////////////////////////// ADC
    // 0593: ; //
    // 0594: ADC:
    // 0595:   decode pg1_JTA ADC     $89         ; ADCA (imm)
    // 0596:   decode pg1_R1  A       $89         ; ADCA (imm)
    // 0597:   decode pg1_R2  IDATA   $89         ; ADCA (imm)
    // 0598:                                                    
    // 0599:   decode pg1_JTA ADC     $C9         ; ADCB (imm)
    // 0600:   decode pg1_R1  B       $C9         ; ADCB (imm)
    // 0601:   decode pg1_R2  IDATA   $C9         ; ADCB (imm)
    // 0602:                                          
    // 0603:   decode pg1_JTB ADC     $99 $A9 $B9 ; ADCA (dir idx ext)
    // 0604:   decode pg1_R1  A       $99 $A9 $B9 ; ADCA (dir idx ext)
    // 0605:   decode pg1_R2  DMEM_RD $99 $A9 $B9 ; ADCA (dir idx ext)
    // 0606:                                          
    // 0607:   decode pg1_JTB ADC     $D9 $E9 $F9 ; ADCB (dir idx ext)
    // 0608:   decode pg1_R1  B       $D9 $E9 $F9 ; ADCB (dir idx ext)
    // 0609:   decode pg1_R2  DMEM_RD $D9 $E9 $F9 ; ADCB (dir idx ext)
    // 0610: 
    // 0611:   DATA_ADDC       R1, R2
    // 0612:   DATA_WRITE      R1
    // 0613: 
    // 0614:   SET_DATA_WIDTH  W_R1
    // 0615: 
    // 0616:   CCR_OP_W        OP_ooXoXXXX ; H is masked for 16bit
    // 0617: 
    // 0618:   JUMP_TABLE_A_NEXT_PC
    // 0619:   micro_op_end
    8'h18: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h4;  // OP_OOXOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h2;  // CARRY_BIT
    end


    // 0620: 
    // 0621: ; //////////////////////////////////////////// ADD
    // 0622: ; //
    // 0623: ADD:
    // 0624:   decode pg1_JTA ADD     $8B         ; ADDA (imm)
    // 0625:   decode pg1_R1  A       $8B         ; ADDA (imm)
    // 0626:   decode pg1_R2  IDATA   $8B         ; ADDA (imm)
    // 0627:                                                    
    // 0628:   decode pg1_JTA ADD     $CB         ; ADDB (imm)
    // 0629:   decode pg1_R1  B       $CB         ; ADDB (imm)
    // 0630:   decode pg1_R2  IDATA   $CB         ; ADDB (imm)
    // 0631:                                                    
    // 0632:   decode pg1_JTA ADD     $C3         ; ADDD (imm)
    // 0633:   decode pg1_R1  D       $C3         ; ADDD (imm)
    // 0634:   decode pg1_R2  IDATA   $C3         ; ADDD (imm)
    // 0635:                              
    // 0636:   decode pg1_JTB ADD     $9B $AB $BB ; ADDA (dir idx ext)
    // 0637:   decode pg1_R1  A       $9B $AB $BB ; ADDA (dir idx ext)
    // 0638:   decode pg1_R2  DMEM_RD $9B $AB $BB ; ADDA (dir idx ext)
    // 0639:                              
    // 0640:   decode pg1_JTB ADD     $DB $EB $FB ; ADDB (dir idx ext)
    // 0641:   decode pg1_R1  B       $DB $EB $FB ; ADDB (dir idx ext)
    // 0642:   decode pg1_R2  DMEM_RD $DB $EB $FB ; ADDB (dir idx ext)
    // 0643:                              
    // 0644:   decode pg1_JTB ADD     $D3 $E3 $F3 ; ADDD (dir idx ext)
    // 0645:   decode pg1_R1  D       $D3 $E3 $F3 ; ADDD (dir idx ext)
    // 0646:   decode pg1_R2  DMEM_RD $D3 $E3 $F3 ; ADDD (dir idx ext)
    // 0647: 
    // 0648:   DATA_ADD        R1, R2
    // 0649:   DATA_WRITE      R1
    // 0650: 
    // 0651:   SET_DATA_WIDTH  W_R1
    // 0652: 
    // 0653:   CCR_OP_W        OP_ooXoXXXX ; H is masked for 16bit
    // 0654: 
    // 0655:   JUMP_TABLE_A_NEXT_PC
    // 0656:   micro_op_end
    8'h19: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h4;  // OP_OOXOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0657: 
    // 0658: 
    // 0659: ; //////////////////////////////////////////// AND
    // 0660: ; //
    // 0661: AND:
    // 0662:   decode pg1_JTA AND     $84         ; ANDA (imm)
    // 0663:   decode pg1_R1  A       $84         ; ANDA (imm)
    // 0664:   decode pg1_R2  IDATA   $84         ; ANDA (imm)
    // 0665:                                                    
    // 0666:   decode pg1_JTA AND     $C4         ; ANDB (imm)
    // 0667:   decode pg1_R1  B       $C4         ; ANDB (imm)
    // 0668:   decode pg1_R2  IDATA   $C4         ; ANDB (imm)
    // 0669:                                      
    // 0670:   decode pg1_JTB AND     $94 $A4 $B4 ; ANDA (dir idx ext)
    // 0671:   decode pg1_R1  A       $94 $A4 $B4 ; ANDA (dir idx ext)
    // 0672:   decode pg1_R2  DMEM_RD $94 $A4 $B4 ; ANDA (dir idx ext)
    // 0673:                                      
    // 0674:   decode pg1_JTB AND     $D4 $E4 $F4 ; ANDB (dir idx ext)
    // 0675:   decode pg1_R1  B       $D4 $E4 $F4 ; ANDB (dir idx ext)
    // 0676:   decode pg1_R2  DMEM_RD $D4 $E4 $F4 ; ANDB (dir idx ext)
    // 0677: 
    // 0678:   DATA_AND        R1, R2
    // 0679:   DATA_WRITE      R1
    // 0680: 
    // 0681:   SET_DATA_WIDTH  W_R1
    // 0682: 
    // 0683:   CCR_OP_W        OP_ooooXXXo 
    // 0684: 
    // 0685:   JUMP_TABLE_A_NEXT_PC
    // 0686:   micro_op_end
    8'h1a: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h4;  // A_AND_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0687: 
    // 0688: ANDCC:
    // 0689:   decode pg1_JTA ANDCC $1C ; ANDCC (imm)
    // 0690:   decode pg1_R1  CCR   $1C ; ANDCC (imm)
    // 0691:   decode pg1_R2  IDATA $1C ; ANDCC (imm)
    // 0692: 
    // 0693:   DATA_AND        R1, R2
    // 0694:   DATA_WRITE      R1
    // 0695: 
    // 0696:   SET_DATA_WIDTH  W_R1
    // 0697: 
    // 0698:   CCR_OP_W        OP_XXXXXXXX ; INFO: Never in a JTA micro-op!
    // 0699: 
    // 0700:   JUMP            GO_NEW_PC
    // 0701:   micro_op_end
    8'h1b: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h31;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h4;  // A_AND_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0702: 
    // 0703: ; //////////////////////////////////////////// BIT
    // 0704: ; //
    // 0705: BIT:
    // 0706:   decode pg1_JTA BIT     $85         ; BITA (imm)
    // 0707:   decode pg1_R1  A       $85         ; BITA (imm)
    // 0708:   decode pg1_R2  IDATA   $85         ; BITA (imm)
    // 0709:                                                 
    // 0710:   decode pg1_JTA BIT     $C5         ; BITB (imm)
    // 0711:   decode pg1_R1  B       $C5         ; BITB (imm)
    // 0712:   decode pg1_R2  IDATA   $C5         ; BITB (imm)
    // 0713:                              
    // 0714:   decode pg1_JTB BIT     $95 $A5 $B5 ; BITA (dir idx ext)
    // 0715:   decode pg1_R1  A       $95 $A5 $B5 ; BITA (dir idx ext)
    // 0716:   decode pg1_R2  DMEM_RD $95 $A5 $B5 ; BITA (dir idx ext)
    // 0717:                              
    // 0718:   decode pg1_JTB BIT     $D5 $E5 $F5 ; BITB (dir idx ext)
    // 0719:   decode pg1_R1  B       $D5 $E5 $F5 ; BITB (dir idx ext)
    // 0720:   decode pg1_R2  DMEM_RD $D5 $E5 $F5 ; BITB (dir idx ext)
    // 0721: 
    // 0722:   DATA_AND        R1, R2
    // 0723: 
    // 0724:   SET_DATA_WIDTH  W_R1
    // 0725: 
    // 0726:   CCR_OP_W        OP_ooooXXXo 
    // 0727: 
    // 0728:   JUMP_TABLE_A_NEXT_PC
    // 0729:   micro_op_end
    8'h1c: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_OP_O = 3'h4;  // A_AND_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0730: 
    // 0731: ; //////////////////////////////////////////// CMP
    // 0732: ; //
    // 0733: CMP:
    // 0734:   decode pg1_JTA CMP     $81         ; CMPA (imm)
    // 0735:   decode pg1_R1  A       $81         ; CMPA (imm)
    // 0736:   decode pg1_R2  IDATA   $81         ; CMPA (imm)
    // 0737:                                                
    // 0738:   decode pg1_JTA CMP     $C1         ; CMPB (imm)
    // 0739:   decode pg1_R1  B       $C1         ; CMPB (imm)
    // 0740:   decode pg1_R2  IDATA   $C1         ; CMPB (imm)
    // 0741:                                                
    // 0742:   decode pg2_JTA CMP     $83         ; CMPD (imm)
    // 0743:   decode pg2_R1  D       $83         ; CMPD (imm)
    // 0744:   decode pg2_R2  IDATA   $83         ; CMPD (imm)
    // 0745:                                                
    // 0746:   decode pg3_JTA CMP     $8C         ; CMPS (imm)
    // 0747:   decode pg3_R1  S       $8C         ; CMPS (imm)
    // 0748:   decode pg3_R2  IDATA   $8C         ; CMPS (imm)
    // 0749:                                                
    // 0750:   decode pg3_JTA CMP     $83         ; CMPU (imm)
    // 0751:   decode pg3_R1  U       $83         ; CMPU (imm)
    // 0752:   decode pg3_R2  IDATA   $83         ; CMPU (imm)
    // 0753:                                                
    // 0754:   decode pg1_JTA CMP     $8C         ; CMPX (imm)
    // 0755:   decode pg1_R1  X       $8C         ; CMPX (imm)
    // 0756:   decode pg1_R2  IDATA   $8C         ; CMPX (imm)
    // 0757:                                                
    // 0758:   decode pg2_JTA CMP     $8C         ; CMPY (imm)
    // 0759:   decode pg2_R1  Y       $8C         ; CMPY (imm)
    // 0760:   decode pg2_R2  IDATA   $8C         ; CMPY (imm)
    // 0761:                              
    // 0762:   decode pg1_JTB CMP     $91 $A1 $B1 ; CMPA (dir idx ext)
    // 0763:   decode pg1_R1  A       $91 $A1 $B1 ; CMPA (dir idx ext)
    // 0764:   decode pg1_R2  DMEM_RD $91 $A1 $B1 ; CMPA (dir idx ext)
    // 0765:                              
    // 0766:   decode pg1_JTB CMP     $D1 $E1 $F1 ; CMPB (dir idx ext)
    // 0767:   decode pg1_R1  B       $D1 $E1 $F1 ; CMPB (dir idx ext)
    // 0768:   decode pg1_R2  DMEM_RD $D1 $E1 $F1 ; CMPB (dir idx ext)
    // 0769:                              
    // 0770:   decode pg2_JTB CMP     $93 $A3 $B3 ; CMPD (dir idx ext)
    // 0771:   decode pg2_R1  D       $93 $A3 $B3 ; CMPD (dir idx ext)
    // 0772:   decode pg2_R2  DMEM_RD $93 $A3 $B3 ; CMPD (dir idx ext)
    // 0773:                              
    // 0774:   decode pg3_JTB CMP     $9C $AC $BC ; CMPS (dir idx ext)
    // 0775:   decode pg3_R1  S       $9C $AC $BC ; CMPS (dir idx ext)
    // 0776:   decode pg3_R2  DMEM_RD $9C $AC $BC ; CMPS (dir idx ext)
    // 0777:                              
    // 0778:   decode pg3_JTB CMP     $93 $A3 $B3 ; CMPU (dir idx ext)
    // 0779:   decode pg3_R1  U       $93 $A3 $B3 ; CMPU (dir idx ext)
    // 0780:   decode pg3_R2  DMEM_RD $93 $A3 $B3 ; CMPU (dir idx ext)
    // 0781:                              
    // 0782:   decode pg1_JTB CMP     $9C $AC $BC ; CMPX (dir idx ext)
    // 0783:   decode pg1_R1  X       $9C $AC $BC ; CMPX (dir idx ext)
    // 0784:   decode pg1_R2  DMEM_RD $9C $AC $BC ; CMPX (dir idx ext)
    // 0785:                              
    // 0786:   decode pg2_JTB CMP     $9C $AC $BC ; CMPY (dir idx ext)
    // 0787:   decode pg2_R1  Y       $9C $AC $BC ; CMPY (dir idx ext)
    // 0788:   decode pg2_R2  DMEM_RD $9C $AC $BC ; CMPY (dir idx ext)
    // 0789: 
    // 0790:   DATA_SUB        R1, R2
    // 0791: 
    // 0792:   SET_DATA_WIDTH  W_R1
    // 0793: 
    // 0794:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 0795: 
    // 0796:   JUMP_TABLE_A_NEXT_PC
    // 0797:   micro_op_end
    8'h1d: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0798: 
    // 0799: ; //////////////////////////////////////////// EOR
    // 0800: ; //
    // 0801: EOR:
    // 0802:   decode pg1_JTA EOR     $88         ; EORA (imm)
    // 0803:   decode pg1_R1  A       $88         ; EORA (imm)
    // 0804:   decode pg1_R2  IDATA   $88         ; EORA (imm)
    // 0805:                                                 
    // 0806:   decode pg1_JTA EOR     $C8         ; EORB (imm)
    // 0807:   decode pg1_R1  B       $C8         ; EORB (imm)
    // 0808:   decode pg1_R2  IDATA   $C8         ; EORB (imm)
    // 0809:                              
    // 0810:   decode pg1_JTB EOR     $98 $A8 $B8 ; EORA (dir idx ext)
    // 0811:   decode pg1_R1  A       $98 $A8 $B8 ; EORA (dir idx ext)
    // 0812:   decode pg1_R2  DMEM_RD $98 $A8 $B8 ; EORA (dir idx ext)
    // 0813:                              
    // 0814:   decode pg1_JTB EOR     $D8 $E8 $F8 ; EORB (dir idx ext)
    // 0815:   decode pg1_R1  B       $D8 $E8 $F8 ; EORB (dir idx ext)
    // 0816:   decode pg1_R2  DMEM_RD $D8 $E8 $F8 ; EORB (dir idx ext)
    // 0817: 
    // 0818:   DATA_XOR        R1, R2
    // 0819:   DATA_WRITE      R1
    // 0820: 
    // 0821:   SET_DATA_WIDTH  W_R1
    // 0822: 
    // 0823:   CCR_OP_W        OP_ooooXXXo 
    // 0824: 
    // 0825:   JUMP_TABLE_A_NEXT_PC
    // 0826:   micro_op_end
    8'h1e: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h6;  // A_XOR_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0827: 
    // 0828: ; //////////////////////////////////////////// LD
    // 0829: ; //
    // 0830: LD:
    // 0831:   decode pg1_JTA LD      $86         ; LDA (imm)
    // 0832:   decode pg1_R1  A       $86         ; LDA (imm)
    // 0833:   decode pg1_R2  IDATA   $86         ; LDA (imm)
    // 0834:                                                 
    // 0835:   decode pg1_JTA LD      $C6         ; LDB (imm)
    // 0836:   decode pg1_R1  B       $C6         ; LDB (imm)
    // 0837:   decode pg1_R2  IDATA   $C6         ; LDB (imm)
    // 0838:                                                 
    // 0839:   decode pg1_JTA LD      $CC         ; LDD (imm)
    // 0840:   decode pg1_R1  D       $CC         ; LDD (imm)
    // 0841:   decode pg1_R2  IDATA   $CC         ; LDD (imm)
    // 0842:                                                 
    // 0843:   decode pg2_JTA LD      $CE         ; LDS (imm)
    // 0844:   decode pg2_R1  S       $CE         ; LDS (imm)
    // 0845:   decode pg2_R2  IDATA   $CE         ; LDS (imm)
    // 0846:                                                 
    // 0847:   decode pg1_JTA LD      $CE         ; LDU (imm)
    // 0848:   decode pg1_R1  U       $CE         ; LDU (imm)
    // 0849:   decode pg1_R2  IDATA   $CE         ; LDU (imm)
    // 0850:                                                 
    // 0851:   decode pg1_JTA LD      $8E         ; LDX (imm)
    // 0852:   decode pg1_R1  X       $8E         ; LDX (imm)
    // 0853:   decode pg1_R2  IDATA   $8E         ; LDX (imm)
    // 0854:                                                 
    // 0855:   decode pg2_JTA LD      $8E         ; LDY (imm)
    // 0856:   decode pg2_R1  Y       $8E         ; LDY (imm)
    // 0857:   decode pg2_R2  IDATA   $8E         ; LDY (imm)
    // 0858:                              
    // 0859:   decode pg1_JTB LD      $96 $A6 $B6 ; LDA (dir idx ext)
    // 0860:   decode pg1_R1  A       $96 $A6 $B6 ; LDA (dir idx ext)
    // 0861:   decode pg1_R2  DMEM_RD $96 $A6 $B6 ; LDA (dir idx ext)
    // 0862:                              
    // 0863:   decode pg1_JTB LD      $D6 $E6 $F6 ; LDB (dir idx ext)
    // 0864:   decode pg1_R1  B       $D6 $E6 $F6 ; LDB (dir idx ext)
    // 0865:   decode pg1_R2  DMEM_RD $D6 $E6 $F6 ; LDB (dir idx ext)
    // 0866:                              
    // 0867:   decode pg1_JTB LD      $DC $EC $FC ; LDD (dir idx ext)
    // 0868:   decode pg1_R1  D       $DC $EC $FC ; LDD (dir idx ext)
    // 0869:   decode pg1_R2  DMEM_RD $DC $EC $FC ; LDD (dir idx ext)
    // 0870:                              
    // 0871:   decode pg2_JTB LD      $DE $EE $FE ; LDS (dir idx ext)
    // 0872:   decode pg2_R1  S       $DE $EE $FE ; LDS (dir idx ext)
    // 0873:   decode pg2_R2  DMEM_RD $DE $EE $FE ; LDS (dir idx ext)
    // 0874:                              
    // 0875:   decode pg1_JTB LD      $DE $EE $FE ; LDU (dir idx ext)
    // 0876:   decode pg1_R1  U       $DE $EE $FE ; LDU (dir idx ext)
    // 0877:   decode pg1_R2  DMEM_RD $DE $EE $FE ; LDU (dir idx ext)
    // 0878:                              
    // 0879:   decode pg1_JTB LD      $9E $AE $BE ; LDX (dir idx ext)
    // 0880:   decode pg1_R1  X       $9E $AE $BE ; LDX (dir idx ext)
    // 0881:   decode pg1_R2  DMEM_RD $9E $AE $BE ; LDX (dir idx ext)
    // 0882:                              
    // 0883:   decode pg2_JTB LD      $9E $AE $BE ; LDY (dir idx ext)
    // 0884:   decode pg2_R1  Y       $9E $AE $BE ; LDY (dir idx ext)
    // 0885:   decode pg2_R2  DMEM_RD $9E $AE $BE ; LDY (dir idx ext)
    // 0886: 
    // 0887:   DATA_PASS_B     R2
    // 0888:   DATA_WRITE      R1
    // 0889: 
    // 0890:   SET_DATA_WIDTH  W_R1
    // 0891: 
    // 0892:   CCR_OP_W        OP_ooooXXXo
    // 0893: 
    // 0894:   JUMP_TABLE_A_NEXT_PC
    // 0895:   micro_op_end
    8'h1f: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0896: 
    // 0897: ; //////////////////////////////////////////// OR
    // 0898: ; //
    // 0899: OR:
    // 0900:   decode pg1_JTA OR      $8A         ; ORA (imm)
    // 0901:   decode pg1_R1  A       $8A         ; ORA (imm)
    // 0902:   decode pg1_R2  IDATA   $8A         ; ORA (imm)
    // 0903:                                                 
    // 0904:   decode pg1_JTA OR      $CA         ; ORB (imm)
    // 0905:   decode pg1_R1  B       $CA         ; ORB (imm)
    // 0906:   decode pg1_R2  IDATA   $CA         ; ORB (imm)
    // 0907:                              
    // 0908:   decode pg1_JTB OR      $9A $AA $BA ; ORA (dir idx ext)
    // 0909:   decode pg1_R1  A       $9A $AA $BA ; ORA (dir idx ext)
    // 0910:   decode pg1_R2  DMEM_RD $9A $AA $BA ; ORA (dir idx ext)
    // 0911:                              
    // 0912:   decode pg1_JTB OR      $DA $EA $FA ; ORB (dir idx ext)
    // 0913:   decode pg1_R1  B       $DA $EA $FA ; ORB (dir idx ext)
    // 0914:   decode pg1_R2  DMEM_RD $DA $EA $FA ; ORB (dir idx ext)
    // 0915: 
    // 0916:   DATA_OR         R1, R2
    // 0917:   DATA_WRITE      R1
    // 0918: 
    // 0919:   SET_DATA_WIDTH  W_R1
    // 0920: 
    // 0921:   CCR_OP_W        OP_ooooXXXo 
    // 0922: 
    // 0923:   JUMP_TABLE_A_NEXT_PC
    // 0924:   micro_op_end
    8'h20: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h5;  // A_OR_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0925: 
    // 0926: ORCC:
    // 0927:   decode pg1_JTA ORCC  $1A ; ORCC (imm)
    // 0928:   decode pg1_R1  CCR   $1A ; ORCC (imm)
    // 0929:   decode pg1_R2  IDATA $1A ; ORCC (imm)
    // 0930: 
    // 0931:   DATA_OR         R1, R2   
    // 0932:   DATA_WRITE      R1
    // 0933: 
    // 0934:   SET_DATA_WIDTH  W_R1
    // 0935: 
    // 0936:   CCR_OP_W        OP_XXXXXXXX ; INFO: Never in a JTA micro-op!
    // 0937: 
    // 0938:   JUMP            GO_NEW_PC
    // 0939:   micro_op_end
    8'h21: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h31;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h5;  // A_OR_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 0940: 
    // 0941: ; //////////////////////////////////////////// SBC
    // 0942: ; //
    // 0943: SBC:
    // 0944:   decode pg1_JTA SBC     $82         ; SBCA (imm)
    // 0945:   decode pg1_R1  A       $82         ; SBCA (imm)
    // 0946:   decode pg1_R2  IDATA   $82         ; SBCA (imm)
    // 0947:                                                 
    // 0948:   decode pg1_JTA SBC     $C2         ; SBCB (imm)
    // 0949:   decode pg1_R1  B       $C2         ; SBCB (imm)
    // 0950:   decode pg1_R2  IDATA   $C2         ; SBCB (imm)
    // 0951:                              
    // 0952:   decode pg1_JTB SBC     $92 $A2 $B2 ; SBCA (dir idx ext)
    // 0953:   decode pg1_R1  A       $92 $A2 $B2 ; SBCA (dir idx ext)
    // 0954:   decode pg1_R2  DMEM_RD $92 $A2 $B2 ; SBCA (dir idx ext)
    // 0955:                                                      
    // 0956:   decode pg1_JTB SBC     $D2 $E2 $F2 ; SBCB (dir idx ext)
    // 0957:   decode pg1_R1  B       $D2 $E2 $F2 ; SBCB (dir idx ext)
    // 0958:   decode pg1_R2  DMEM_RD $D2 $E2 $F2 ; SBCB (dir idx ext)
    // 0959: 
    // 0960:   DATA_SUBC       R1, R2
    // 0961:   DATA_WRITE      R1
    // 0962: 
    // 0963:   SET_DATA_WIDTH  W_R1
    // 0964: 
    // 0965:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 0966: 
    // 0967:   JUMP_TABLE_A_NEXT_PC
    // 0968:   micro_op_end
    8'h22: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h2;  // CARRY_BIT
    end


    // 0969: 
    // 0970: ; //////////////////////////////////////////// SUB
    // 0971: ; //
    // 0972: SUB:
    // 0973:   decode pg1_JTA SUB     $80         ; SUBA (imm)
    // 0974:   decode pg1_R1  A       $80         ; SUBA (imm)
    // 0975:   decode pg1_R2  IDATA   $80         ; SUBA (imm)
    // 0976:                                                 
    // 0977:   decode pg1_JTA SUB     $C0         ; SUBB (imm)
    // 0978:   decode pg1_R1  B       $C0         ; SUBB (imm)
    // 0979:   decode pg1_R2  IDATA   $C0         ; SUBB (imm)
    // 0980:                                                 
    // 0981:   decode pg1_JTA SUB     $83         ; SUBD (imm)
    // 0982:   decode pg1_R1  D       $83         ; SUBD (imm)
    // 0983:   decode pg1_R2  IDATA   $83         ; SUBD (imm)
    // 0984:                              
    // 0985:   decode pg1_JTB SUB     $90 $A0 $B0 ; SUBA (dir idx ext)
    // 0986:   decode pg1_R1  A       $90 $A0 $B0 ; SUBA (dir idx ext)
    // 0987:   decode pg1_R2  DMEM_RD $90 $A0 $B0 ; SUBA (dir idx ext)
    // 0988:                                                       
    // 0989:   decode pg1_JTB SUB     $D0 $E0 $F0 ; SUBB (dir idx ext)
    // 0990:   decode pg1_R1  B       $D0 $E0 $F0 ; SUBB (dir idx ext)
    // 0991:   decode pg1_R2  DMEM_RD $D0 $E0 $F0 ; SUBB (dir idx ext)
    // 0992:                                                       
    // 0993:   decode pg1_JTB SUB     $93 $A3 $B3 ; SUBD (dir idx ext)
    // 0994:   decode pg1_R1  D       $93 $A3 $B3 ; SUBD (dir idx ext)
    // 0995:   decode pg1_R2  DMEM_RD $93 $A3 $B3 ; SUBD (dir idx ext)
    // 0996: 
    // 0997:   DATA_SUB        R1, R2
    // 0998:   DATA_WRITE      R1
    // 0999: 
    // 1000:   SET_DATA_WIDTH  W_R1
    // 1001: 
    // 1002:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected (8-bit)
    // 1003: 
    // 1004:   JUMP_TABLE_A_NEXT_PC
    // 1005:   micro_op_end
    8'h23: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h1;  // A_PLUS_NOT_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h2;  // OP_OOOOXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 1006: 
    // 1007: 
    // 1008: ; //
    // 1009: ; ////////////////////////////////////////////////////////////////////////////
    // 1010: 
    // 1011: 
    // 1012: ; ////////////////////////////////////////////////////////////////////////////
    // 1013: ;                        STORE INSTRUCTIONS
    // 1014: ; ////////////////////////////////////////////////////////////////////////////
    // 1015: ; //
    // 1016: 
    // 1017: ; //////////////////////////////////////////// ST
    // 1018: ; //
    // 1019: ST:
    // 1020:   decode pg1_JTA ST    $97 $B7 ; STA (dir ext)
    // 1021:   decode pg1_R1  A     $97 $B7 ; STA (dir ext)
    // 1022:   decode pg1_AR  IDATA $97 $B7 ; STA (dir ext)
    // 1023:                            
    // 1024:   decode pg1_JTA ST    $D7 $F7 ; STB (dir ext)
    // 1025:   decode pg1_R1  B     $D7 $F7 ; STB (dir ext)
    // 1026:   decode pg1_AR  IDATA $D7 $F7 ; STB (dir ext)
    // 1027:                            
    // 1028:   decode pg1_JTA ST    $DD $FD ; STD (dir ext)
    // 1029:   decode pg1_R1  D     $DD $FD ; STD (dir ext)
    // 1030:   decode pg1_AR  IDATA $DD $FD ; STD (dir ext)
    // 1031:                            
    // 1032:   decode pg2_JTA ST    $DF $FF ; STS (dir ext)
    // 1033:   decode pg2_R1  S     $DF $FF ; STS (dir ext)
    // 1034:   decode pg2_AR  IDATA $DF $FF ; STS (dir ext)
    // 1035:                            
    // 1036:   decode pg1_JTA ST    $DF $FF ; STU (dir ext)
    // 1037:   decode pg1_R1  U     $DF $FF ; STU (dir ext)
    // 1038:   decode pg1_AR  IDATA $DF $FF ; STU (dir ext)
    // 1039:                            
    // 1040:   decode pg1_JTA ST    $9F $BF ; STX (dir ext)
    // 1041:   decode pg1_R1  X     $9F $BF ; STX (dir ext)
    // 1042:   decode pg1_AR  IDATA $9F $BF ; STX (dir ext)
    // 1043:                            
    // 1044:   decode pg2_JTA ST    $9F $BF ; STY (dir ext)
    // 1045:   decode pg2_R1  Y     $9F $BF ; STY (dir ext)
    // 1046:   decode pg2_AR  IDATA $9F $BF ; STY (dir ext)
    // 1047:                            
    // 1048:   decode pg1_JTB ST    $A7     ; STA (idx)
    // 1049:   decode pg1_R1  A     $A7     ; STA (idx)
    // 1050:   decode pg1_AR  EA    $A7     ; STA (idx)
    // 1051:                                    
    // 1052:   decode pg1_JTB ST    $E7     ; STB (idx)
    // 1053:   decode pg1_R1  B     $E7     ; STB (idx)
    // 1054:   decode pg1_AR  EA    $E7     ; STB (idx)
    // 1055:                                    
    // 1056:   decode pg1_JTB ST    $ED     ; STD (idx)
    // 1057:   decode pg1_R1  D     $ED     ; STD (idx)
    // 1058:   decode pg1_AR  EA    $ED     ; STD (idx)
    // 1059:                                    
    // 1060:   decode pg2_JTB ST    $EF     ; STS (idx)
    // 1061:   decode pg2_R1  S     $EF     ; STS (idx)
    // 1062:   decode pg2_AR  EA    $EF     ; STS (idx)
    // 1063:                                    
    // 1064:   decode pg1_JTB ST    $EF     ; STU (idx)
    // 1065:   decode pg1_R1  U     $EF     ; STU (idx)
    // 1066:   decode pg1_AR  EA    $EF     ; STU (idx)
    // 1067:                                    
    // 1068:   decode pg1_JTB ST    $AF     ; STX (idx)
    // 1069:   decode pg1_R1  X     $AF     ; STX (idx)
    // 1070:   decode pg1_AR  EA    $AF     ; STX (idx)
    // 1071:                                    
    // 1072:   decode pg2_JTB ST    $AF     ; STY (idx)
    // 1073:   decode pg2_R1  Y     $AF     ; STY (idx)
    // 1074:   decode pg2_AR  EA    $AF     ; STY (idx)
    // 1075: 
    // 1076:   DATA_PASS_A     R1
    // 1077: 
    // 1078:   SET_DATA_WIDTH  W_R1
    // 1079: 
    // 1080:   CCR_OP_W        OP_ooooXXXo
    // 1081: 
    // 1082:   ADDR_PASS       AR
    // 1083:   DMEM_STORE_W
    // 1084: 
    // 1085:   JUMP_TABLE_A_NEXT_PC
    // 1086:   micro_op_end
    8'h24: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
    end


    // 1087: 
    // 1088: ; //
    // 1089: ; ////////////////////////////////////////////////////////////////////////////
    // 1090: 
    // 1091: 
    // 1092: ; ////////////////////////////////////////////////////////////////////////////
    // 1093: ;                   MODIFY MEMORY OR ACCUMULATOR INSTRUCTIONS
    // 1094: ; ////////////////////////////////////////////////////////////////////////////
    // 1095: ; //
    // 1096: 
    // 1097: ; //////////////////////////////////////////// ASL LSL
    // 1098: ; //
    // 1099: ASL_LSL:
    // 1100:   decode pg1_JTA ASL_LSL $48         ; ASLA LSLA (inh)
    // 1101:   decode pg1_R1  A       $48         ; ASLA LSLA (inh)
    // 1102:                                         
    // 1103:   decode pg1_JTA ASL_LSL $58         ; ASLB LSLB (inh)
    // 1104:   decode pg1_R1  B       $58         ; ASLB LSLB (inh)
    // 1105:                              
    // 1106:   decode pg1_JTB ASL_LSL $08 $68 $78 ; ASL LSL (dir idx ext)
    // 1107:   decode pg1_R1  DMEM_RD $08 $68 $78 ; ASL LSL (dir idx ext)
    // 1108: 
    // 1109:   DATA_LSHIFT_W   R1, ZERO_BIT
    // 1110:   DATA_WRITE      R1
    // 1111: 
    // 1112:   SET_DATA_WIDTH  W_R1
    // 1113: 
    // 1114:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 1115: 
    // 1116:   ADDR_PASS       EA
    // 1117:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1118: 
    // 1119:   JUMP_TABLE_A_NEXT_PC
    // 1120:   micro_op_end
    8'h25: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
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


    // 1121: 
    // 1122: ; //////////////////////////////////////////// ASR
    // 1123: ; //
    // 1124: ASR:
    // 1125:   decode pg1_JTA ASR     $47         ; ASRA (inh)
    // 1126:   decode pg1_R1  A       $47         ; ASRA (inh)
    // 1127:                                          
    // 1128:   decode pg1_JTA ASR     $57         ; ASRB (inh)
    // 1129:   decode pg1_R1  B       $57         ; ASRB (inh)
    // 1130:                              
    // 1131:   decode pg1_JTB ASR     $07 $67 $77 ; ASR (dir idx ext)
    // 1132:   decode pg1_R1  DMEM_RD $07 $67 $77 ; ASR (dir idx ext)
    // 1133: 
    // 1134:   DATA_RSHIFT_W   SIGN_BIT, R1
    // 1135:   DATA_WRITE      R1
    // 1136: 
    // 1137:   SET_DATA_WIDTH  W_R1
    // 1138: 
    // 1139:   CCR_OP_W        OP_ooooXXoX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 1140: 
    // 1141:   ADDR_PASS       EA
    // 1142:   DMEM_STORE_W  ; Disabled for inherent addressing modes
    // 1143: 
    // 1144:   JUMP_TABLE_A_NEXT_PC
    // 1145:   micro_op_end
    8'h26: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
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


    // 1146: 
    // 1147: ; //////////////////////////////////////////// CLR
    // 1148: ; //
    // 1149: ; // This is a little different than other memory modify
    // 1150: ; // instructions. It does not load the memory first like
    // 1151: ; // the 6809. It just writes a zero to be more efficient
    // 1152: CLR:
    // 1153: 
    // 1154:   decode pg1_JTA CLR     $4F     ; CLRA (inh)
    // 1155:   decode pg1_R1  A       $4F     ; CLRA (inh)
    // 1156:                                      
    // 1157:   decode pg1_JTA CLR     $5F     ; CLRB (inh)
    // 1158:   decode pg1_R1  B       $5F     ; CLRB (inh)
    // 1159:                            
    // 1160:   decode pg1_JTA CLR     $0F $7F ; CLR (dir ext)
    // 1161:   decode pg1_R1  DMEM_RD $0F $7F ; CLR (dir ext) sets 8bit width
    // 1162:   decode pg1_AR  IDATA   $0F $7F ; CLR (dir ext)
    // 1163:                            
    // 1164:   decode pg1_JTB CLR     $6F     ; CLR (idx)
    // 1165:   decode pg1_R1  DMEM_RD $6F     ; CLR (idx) sets 8bit width
    // 1166:   decode pg1_AR  EA      $6F     ; CLR (idx)
    // 1167: 
    // 1168:   DATA_PASS_B     ZERO 
    // 1169:   DATA_WRITE      R1
    // 1170: 
    // 1171:   SET_DATA_WIDTH  W_R1
    // 1172: 
    // 1173:   CCR_OP_W        OP_ooooXXXX
    // 1174: 
    // 1175:   ADDR_PASS       AR
    // 1176:   DMEM_STORE_W  ; Disabled for inherent addressing modes
    // 1177: 
    // 1178:   JUMP_TABLE_A_NEXT_PC
    // 1179:   micro_op_end
    8'h27: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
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


    // 1180: 
    // 1181: ; //////////////////////////////////////////// COM
    // 1182: ; //
    // 1183: COM:
    // 1184:   decode pg1_JTA COM     $43         ; COMA (inh)
    // 1185:   decode pg1_R1  A       $43         ; COMA (inh)
    // 1186:   decode pg1_R2  A       $43         ; COMA (inh)
    // 1187:                                          
    // 1188:   decode pg1_JTA COM     $53         ; COMB (inh)
    // 1189:   decode pg1_R1  B       $53         ; COMB (inh)
    // 1190:   decode pg1_R2  B       $53         ; COMB (inh)
    // 1191:                              
    // 1192:   decode pg1_JTB COM     $03 $63 $73 ; COM (dir idx ext)
    // 1193:   decode pg1_R1  DMEM_RD $03 $63 $73 ; COM (dir idx ext) sets 8bit width
    // 1194:   decode pg1_R2  DMEM_RD $03 $63 $73 ; COM (dir idx ext)
    // 1195: 
    // 1196:   DATA_INVERT_B   R2
    // 1197:   DATA_WRITE      R1
    // 1198: 
    // 1199:   SET_DATA_WIDTH  W_R1
    // 1200: 
    // 1201:   CCR_OP_W        OP_ooooXXXX ; INFO Carry should be set to 1 for 6800 compatibility
    // 1202: 
    // 1203:   ADDR_PASS       EA
    // 1204:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1205: 
    // 1206:   JUMP_TABLE_A_NEXT_PC
    // 1207:   micro_op_end
    8'h28: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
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


    // 1208: 
    // 1209: ; //////////////////////////////////////////// DEC
    // 1210: ; //
    // 1211: DEC:
    // 1212:   decode pg1_JTA DEC     $4A         ; DECA (inh)
    // 1213:   decode pg1_R1  A       $4A         ; DECA (inh)
    // 1214:                                          
    // 1215:   decode pg1_JTA DEC     $5A         ; DECB (inh)
    // 1216:   decode pg1_R1  B       $5A         ; DECB (inh)
    // 1217:                              
    // 1218:   decode pg1_JTB DEC     $0A $6A $7A ; DEC (dir idx ext)
    // 1219:   decode pg1_R1  DMEM_RD $0A $6A $7A ; DEC (dir idx ext)
    // 1220: 
    // 1221:   DATA_DEC        R1
    // 1222:   DATA_WRITE      R1
    // 1223: 
    // 1224:   SET_DATA_WIDTH  W_R1
    // 1225:   
    // 1226:   CCR_OP_W        OP_ooooXXXo
    // 1227: 
    // 1228:   ADDR_PASS       EA
    // 1229:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1230: 
    // 1231:   JUMP_TABLE_A_NEXT_PC
    // 1232:   micro_op_end
    8'h29: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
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


    // 1233: 
    // 1234: ; //////////////////////////////////////////// INC
    // 1235: ; //
    // 1236: INC:
    // 1237:   decode pg1_JTA INC     $4C         ; INCA (inh)
    // 1238:   decode pg1_R1  A       $4C         ; INCA (inh)
    // 1239:                                          
    // 1240:   decode pg1_JTA INC     $5C         ; INCB (inh)
    // 1241:   decode pg1_R1  B       $5C         ; INCB (inh)
    // 1242:                              
    // 1243:   decode pg1_JTB INC     $0C $6C $7C ; INC (dir idx ext)
    // 1244:   decode pg1_R1  DMEM_RD $0C $6C $7C ; INC (dir idx ext)
    // 1245: 
    // 1246:   DATA_INC        R1
    // 1247:   DATA_WRITE      R1
    // 1248: 
    // 1249:   SET_DATA_WIDTH  W_R1
    // 1250: 
    // 1251:   CCR_OP_W        OP_ooooXXXo
    // 1252: 
    // 1253:   ADDR_PASS       EA
    // 1254:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1255: 
    // 1256:   JUMP_TABLE_A_NEXT_PC
    // 1257:   micro_op_end
    8'h2a: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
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


    // 1258: 
    // 1259: ; //////////////////////////////////////////// LSR
    // 1260: ; //
    // 1261: LSR:
    // 1262:   decode pg1_JTA LSR     $44         ; LSRA (inh)
    // 1263:   decode pg1_R1  A       $44         ; LSRA (inh)
    // 1264:                                          
    // 1265:   decode pg1_JTA LSR     $54         ; LSRB (inh)
    // 1266:   decode pg1_R1  B       $54         ; LSRB (inh)
    // 1267:                              
    // 1268:   decode pg1_JTB LSR     $04 $64 $74 ; LSR (dir idx ext)
    // 1269:   decode pg1_R1  DMEM_RD $04 $64 $74 ; LSR (dir idx ext)
    // 1270: 
    // 1271:   DATA_RSHIFT_W   ZERO_BIT, R1
    // 1272:   DATA_WRITE      R1
    // 1273: 
    // 1274:   SET_DATA_WIDTH  W_R1
    // 1275: 
    // 1276:   CCR_OP_W        OP_ooooXXoX
    // 1277: 
    // 1278:   ADDR_PASS       EA
    // 1279:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1280: 
    // 1281:   JUMP_TABLE_A_NEXT_PC
    // 1282:   micro_op_end
    8'h2b: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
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


    // 1283: 
    // 1284: ; //////////////////////////////////////////// NEG
    // 1285: ; //
    // 1286: NEG:
    // 1287:   decode pg1_JTA NEG     $40         ; NEGA (inh)
    // 1288:   decode pg1_R1  A       $40         ; NEGA (inh)
    // 1289:   decode pg1_R2  A       $40         ; NEGA (inh)
    // 1290:                                          
    // 1291:   decode pg1_JTA NEG     $50         ; NEGB (inh)
    // 1292:   decode pg1_R1  B       $50         ; NEGB (inh)
    // 1293:   decode pg1_R2  B       $50         ; NEGB (inh)
    // 1294:                                          
    // 1295:   decode pg1_JTB NEG     $00 $60 $70 ; NEG (dir idx ext)
    // 1296:   decode pg1_R1  DMEM_RD $00 $60 $70 ; NEG (dir idx ext) sets 8bit width
    // 1297:   decode pg1_R2  DMEM_RD $00 $60 $70 ; NEG (dir idx ext)
    // 1298: 
    // 1299:   DATA_SUB        ZERO, R2
    // 1300:   DATA_WRITE      R1
    // 1301: 
    // 1302:   SET_DATA_WIDTH  W_R1
    // 1303: 
    // 1304:   CCR_OP_W        OP_ooooXXXX ; INFO: Spec H Undefined, Turbo9 H not affected
    // 1305: 
    // 1306:   ADDR_PASS       EA
    // 1307:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1308: 
    // 1309:   JUMP_TABLE_A_NEXT_PC
    // 1310:   micro_op_end
    8'h2c: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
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


    // 1311: 
    // 1312: ; //////////////////////////////////////////// ROL
    // 1313: ; //
    // 1314: ROL:
    // 1315:   decode pg1_JTA ROL     $49         ; ROLA (inh)
    // 1316:   decode pg1_R1  A       $49         ; ROLA (inh)
    // 1317:                                          
    // 1318:   decode pg1_JTA ROL     $59         ; ROLB (inh)
    // 1319:   decode pg1_R1  B       $59         ; ROLB (inh)
    // 1320:                                          
    // 1321:   decode pg1_JTB ROL     $09 $69 $79 ; ROL (dir idx ext)
    // 1322:   decode pg1_R1  DMEM_RD $09 $69 $79 ; ROL (dir idx ext)
    // 1323: 
    // 1324:   DATA_LSHIFT_W   R1, CARRY_BIT
    // 1325:   DATA_WRITE      R1
    // 1326: 
    // 1327:   SET_DATA_WIDTH  W_R1
    // 1328: 
    // 1329:   CCR_OP_W        OP_ooooXXXX
    // 1330: 
    // 1331:   ADDR_PASS       EA
    // 1332:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1333: 
    // 1334:   JUMP_TABLE_A_NEXT_PC
    // 1335:   micro_op_end
    8'h2d: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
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


    // 1336: 
    // 1337: ; //////////////////////////////////////////// ROR
    // 1338: ; //
    // 1339: ROR:
    // 1340:   decode pg1_JTA ROR     $46         ; RORA (inh)
    // 1341:   decode pg1_R1  A       $46         ; RORA (inh)
    // 1342:                                                    
    // 1343:   decode pg1_JTA ROR     $56         ; RORB (inh)
    // 1344:   decode pg1_R1  B       $56         ; RORB (inh)
    // 1345:                              
    // 1346:   decode pg1_JTB ROR     $06 $66 $76 ; ROR (dir idx ext)
    // 1347:   decode pg1_R1  DMEM_RD $06 $66 $76 ; ROR (dir idx ext)
    // 1348: 
    // 1349:   DATA_RSHIFT_W   CARRY_BIT, R1
    // 1350:   DATA_WRITE      R1
    // 1351: 
    // 1352:   SET_DATA_WIDTH  W_R1
    // 1353: 
    // 1354:   CCR_OP_W        OP_ooooXXoX
    // 1355: 
    // 1356:   ADDR_PASS       EA
    // 1357:   DMEM_STORE_W ; Disabled for inherent addressing modes
    // 1358: 
    // 1359:   JUMP_TABLE_A_NEXT_PC
    // 1360:   micro_op_end
    8'h2e: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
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


    // 1361: 
    // 1362: ; //////////////////////////////////////////// TST
    // 1363: ; //
    // 1364: TST:
    // 1365:   decode pg1_JTA TST     $4D         ; TSTA (inh)
    // 1366:   decode pg1_R1  A       $4D         ; TSTA (inh)
    // 1367:                                          
    // 1368:   decode pg1_JTA TST     $5D         ; TSTB (inh)
    // 1369:   decode pg1_R1  B       $5D         ; TSTB (inh)
    // 1370:                              
    // 1371:   decode pg1_JTB TST     $0D $6D $7D ; TST (dir idx ext)
    // 1372:   decode pg1_R1  DMEM_RD $0D $6D $7D ; TST (dir idx ext)
    // 1373: 
    // 1374:   DATA_PASS_A     R1 ; Pass A, B or DMEM
    // 1375: 
    // 1376:   SET_DATA_WIDTH  W_R1
    // 1377: 
    // 1378:   CCR_OP_W        OP_ooooXXXo
    // 1379: 
    // 1380:   JUMP_TABLE_A_NEXT_PC
    // 1381:   micro_op_end
    8'h2f: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_CCR_OP_O = 4'h3;  // OP_OOOOXXXO
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 1382: 
    // 1383: ; //
    // 1384: ; ////////////////////////////////////////////////////////////////////////////
    // 1385: 
    // 1386: 
    // 1387: 
    // 1388: ; ////////////////////////////////////////////////////////////////////////////
    // 1389: ;                        JUMP & BRANCH INSTRUCTIONS
    // 1390: ; ////////////////////////////////////////////////////////////////////////////
    // 1391: ; //
    // 1392: 
    // 1393: ; //////////////////////////////////////////// BRANCH
    // 1394: ; //
    // 1395: BRANCH:
    // 1396:   decode pg1_JTA BRANCH $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1397:   decode pg1_JTB JMP    $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1398:   decode pg1_R1  PC     $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1399:   decode pg1_R2  EA     $20 $21 $22 $23 ; BRA BRN BHI BLS
    // 1400:                                             
    // 1401:   decode pg1_JTA BRANCH $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1402:   decode pg1_JTB JMP    $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1403:   decode pg1_R1  PC     $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1404:   decode pg1_R2  EA     $24 $25 $26 $27 ; BCC BCS BNE BEQ
    // 1405:                                             
    // 1406:   decode pg1_JTA BRANCH $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1407:   decode pg1_JTB JMP    $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1408:   decode pg1_R1  PC     $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1409:   decode pg1_R2  EA     $28 $29 $2A $2B ; BVC BVS BPL BMI
    // 1410:                                             
    // 1411:   decode pg1_JTA BRANCH $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1412:   decode pg1_JTB JMP    $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1413:   decode pg1_R1  PC     $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1414:   decode pg1_R2  EA     $2C $2D $2E $2F ; BGE BLT BGT BLE
    // 1415:                                             
    // 1416:   decode pg1_JTA BRANCH $16             ; LBRA On page 1!
    // 1417:   decode pg1_JTB JMP    $16             ; LBRA
    // 1418:   decode pg1_R1  PC     $16             ; LBRA 
    // 1419:   decode pg1_R2  EA     $16             ; LBRA 
    // 1420:                 
    // 1421:   decode pg1_JTA BRANCH $8D $17         ; BSR LBSR // FIXME could do this without JUMP_TABLE_A
    // 1422:   decode pg1_JTB JSR    $8D $17         ; BSR LBSR // FIXME check if smaller area
    // 1423:   decode pg1_R1  PC     $8D $17         ; BSR LBSR
    // 1424:   decode pg1_R2  EA     $8D $17         ; BSR LBSR
    // 1425:   decode pg1_AR  S      $8D $17         ; BSR LBSR
    // 1426:                             
    // 1427: ; Another LBRA hidden on Page 2!
    // 1428:   decode pg2_JTA BRANCH $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1429:   decode pg2_JTB JMP    $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1430:   decode pg2_R1  PC     $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1431:   decode pg2_R2  EA     $20 $21 $22 $23 ; LBRA LBRN LBHI LBLS
    // 1432:                                                                   
    // 1433:   decode pg2_JTA BRANCH $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1434:   decode pg2_JTB JMP    $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1435:   decode pg2_R1  PC     $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1436:   decode pg2_R2  EA     $24 $25 $26 $27 ; LBCC LBCS LBNE LBEQ
    // 1437:                                                                   
    // 1438:   decode pg2_JTA BRANCH $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1439:   decode pg2_JTB JMP    $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1440:   decode pg2_R1  PC     $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1441:   decode pg2_R2  EA     $28 $29 $2A $2B ; LBVC LBVS LBPL LBMI
    // 1442:                                                                   
    // 1443:   decode pg2_JTA BRANCH $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1444:   decode pg2_JTB JMP    $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1445:   decode pg2_R1  PC     $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1446:   decode pg2_R2  EA     $2C $2D $2E $2F ; LBGE LBLT LBGT LBLE
    // 1447: 
    // 1448:   DATA_ADD        R1, IDATA ; PC + signed offset
    // 1449:   DATA_WRITE      EA
    // 1450: 
    // 1451:   SET_DATA_WIDTH  W_R1
    // 1452: 
    // 1453:   IF              BRANCH_COND
    // 1454:   JUMP_TABLE_B
    // 1455:   micro_op_end
    8'h30: begin
      CV_MICRO_SEQ_OP_O = 3'h4;  // OP_JUMP_TABLE_B
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h6;  // IDATA
      CV_DATA_ALU_WR_SEL_O = 4'hc;  // EA
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h8;  // BRANCH_COND
    end


    // 1456: 
    // 1457: GO_NEW_PC:
    // 1458:   JUMP_TABLE_A_NEXT_PC
    // 1459:   micro_op_end
    8'h31: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
    end


    // 1460: 
    // 1461: ; //////////////////////////////////////////// JMP
    // 1462: ; //
    // 1463: JMP:
    // 1464:   decode pg1_JTA JMP   $0E $7E ; JMP (dir ext)
    // 1465:   decode pg1_R1  PC    $0E $7E ; JMP (dir ext)
    // 1466:   decode pg1_R2  IDATA $0E $7E ; JMP (dir ext)
    // 1467:                                    
    // 1468:   decode pg1_JTB JMP   $6E     ; JMP (idx)
    // 1469:   decode pg1_R1  PC    $6E     ; JMP (idx)
    // 1470:   decode pg1_R2  EA    $6E     ; JMP (idx)
    // 1471: 
    // 1472:   DATA_PASS_B     R2 ; IDATA or EA
    // 1473:   DATA_WRITE      R1 ; PC
    // 1474: 
    // 1475:   JUMP            GO_NEW_PC ; PC must be written before "JUMP_TABLE_A_NEXT_PC"
    // 1476:   micro_op_end
    8'h32: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h31;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h0;  // R2
      CV_DATA_ALU_WR_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 1477: 
    // 1478: 
    // 1479: ; ////////////////////////////////////////////////////////////////////////////
    // 1480: 
    // 1481: 
    // 1482: 
    // 1483: ; ////////////////////////////////////////////////////////////////////////////
    // 1484: ;                        STACK INSTRUCTIONS
    // 1485: ; ////////////////////////////////////////////////////////////////////////////
    // 1486: ; //
    // 1487: 
    // 1488: 
    // 1489: ; //////////////////////////////////////////// JSR
    // 1490: ; //
    // 1491: JSR:
    // 1492:   decode pg1_JTA JSR   $9D $BD ; JSR (dir ext)
    // 1493:   decode pg1_R1  PC    $9D $BD ; JSR (dir ext)
    // 1494:   decode pg1_R2  IDATA $9D $BD ; JSR (dir ext)
    // 1495:   decode pg1_AR  S     $9D $BD ; JSR (dir ext)
    // 1496:                                  
    // 1497:   decode pg1_JTB JSR   $AD     ; JSR (idx)
    // 1498:   decode pg1_R1  PC    $AD     ; JSR (idx)
    // 1499:   decode pg1_R2  EA    $AD     ; JSR (idx)
    // 1500:   decode pg1_AR  S     $AD     ; JSR (idx)
    // 1501: 
    // 1502:   DATA_PASS_A     R1 ; PC
    // 1503: 
    // 1504:   SET_DATA_WIDTH  W_R1
    // 1505: 
    // 1506:   STACK_PUSH      AR
    // 1507:   DMEM_STORE_W
    // 1508: 
    // 1509:   JUMP            JMP 
    // 1510:   micro_op_end
    8'h33: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h32;  // JMP
      CV_DATA_ALU_A_SEL_O = 4'h8;  // R1
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
      CV_STACK_OP_O = 2'h2;  // STACK_OP_PUSH
    end


    // 1511: 
    // 1512: ; //////////////////////////////////////////// RTS
    // 1513: ; //
    // 1514: RTS:
    // 1515:   decode pg1_JTA RTS      $39 ; RTS
    // 1516:   decode pg1_R1  PC       $39 ; RTS
    // 1517:   decode pg1_R2  DMEM_RD  $39 ; RTS
    // 1518:   decode pg1_AR  S        $39 ; RTS
    // 1519: 
    // 1520:   SET_DATA_WIDTH  W_R1
    // 1521:   
    // 1522:   STACK_PULL      AR
    // 1523:   DMEM_LOAD_W
    // 1524:   
    // 1525:   JUMP            JMP
    // 1526:   micro_op_end
    8'h34: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h32;  // JMP
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h0;  // W_R1
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1527: 
    // 1528: ; //////////////////////////////////////////// RTI
    // 1529: ; //
    // 1530: RTI:
    // 1531:   decode pg1_JTA RTI      $3B ; RTI
    // 1532:   decode pg1_R1  PC       $3B ; RTI
    // 1533:   decode pg1_R2  DMEM_RD  $3B ; RTI
    // 1534:   decode pg1_AR  S        $3B ; RTI
    // 1535:   
    // 1536:   STACK_PULL      ZERO  ; Prime the decode pipeline!
    // 1537:   micro_op_end
    8'h35: begin
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1538: 
    // 1539:   SET_DATA_WIDTH  W_STACK_REG
    // 1540:   
    // 1541:   STACK_PULL      AR
    // 1542:   DMEM_LOAD_W
    // 1543:   micro_op_end
    8'h36: begin
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1544: 
    // 1545: RTI_CCR:
    // 1546:   DATA_PASS_B     DMEM_RD
    // 1547:   DATA_WRITE      STACK_REG
    // 1548: 
    // 1549:   CCR_OP_W        OP_XXXXXXXX ; FIXME get rid of this requirement
    // 1550:   micro_op_end
    8'h37: begin
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'h0;  // STACK_REG
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 1551: 
    // 1552: RTI_TEST_E:
    // 1553:   IF              E_CLEAR
    // 1554:   JUMP            RTS
    // 1555:   micro_op_end
    8'h38: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h34;  // RTS
      CV_MICRO_SEQ_COND_SEL_O = 4'h6;  // E_CLEAR
    end


    // 1556: 
    // 1557: RTI_PUL_ALL:
    // 1558:   SET_DATA_WIDTH  W_STACK_REG
    // 1559:   
    // 1560:   STACK_PULL      AR
    // 1561:   DMEM_LOAD_W
    // 1562:   
    // 1563:   JUMP            PUL_LOOP
    // 1564:   micro_op_end
    8'h39: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h3c;  // PUL_LOOP
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1565: 
    // 1566: 
    // 1567: ; //////////////////////////////////////////// PULS PULU
    // 1568: ; //
    // 1569: PUL:
    // 1570:   decode pg1_JTA PUL  $35 ; PULS
    // 1571:   decode pg1_AR  S    $35 ; PULS
    // 1572: 
    // 1573:   decode pg1_JTA PUL  $37 ; PULU
    // 1574:   decode pg1_AR  U    $37 ; PULU
    // 1575: 
    // 1576:   
    // 1577:   STACK_PULL      ZERO  ; Prime the decode pipeline!
    // 1578:   
    // 1579:   IF              STACK_DONE
    // 1580:   JUMP            NOP
    // 1581:   micro_op_end
    8'h3a: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'he;  // NOP
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1582:   
    // 1583:   SET_DATA_WIDTH  W_STACK_REG
    // 1584:   
    // 1585:   STACK_PULL      AR
    // 1586:   DMEM_LOAD_W
    // 1587:   
    // 1588:   IF              STACK_DONE
    // 1589:   JUMP            PUL_DONE
    // 1590:   micro_op_end
    8'h3b: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h3d;  // PUL_DONE
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1591: 
    // 1592: PUL_LOOP:
    // 1593:   DATA_PASS_B     DMEM_RD
    // 1594:   DATA_WRITE      STACK_REG
    // 1595: 
    // 1596:   CCR_OP_W        OP_XXXXXXXX ; FIXME get rid of this requirement
    // 1597:   
    // 1598:   SET_DATA_WIDTH  W_STACK_REG
    // 1599: 
    // 1600:   STACK_PULL      AR
    // 1601:   DMEM_LOAD_W
    // 1602: 
    // 1603:   IF              STACK_NEXT
    // 1604:   JUMP            PUL_LOOP
    // 1605:   micro_op_end
    8'h3c: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h3c;  // PUL_LOOP
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'h0;  // STACK_REG
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h3;  // STACK_NEXT
      CV_DMEM_OP_O = 2'h2;  // DMEM_OP_RD
      CV_STACK_OP_O = 2'h1;  // STACK_OP_PULL
    end


    // 1606: 
    // 1607: PUL_DONE:
    // 1608:   DATA_PASS_B     DMEM_RD
    // 1609:   DATA_WRITE      STACK_REG
    // 1610: 
    // 1611:   CCR_OP_W        OP_XXXXXXXX ; FIXME get rid of this requirement
    // 1612: 
    // 1613:   JUMP            GO_NEW_PC ; PC must be written before "JUMP_TABLE_A_NEXT_PC" FIXME?
    // 1614:   micro_op_end
    8'h3d: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h31;  // GO_NEW_PC
      CV_DATA_ALU_A_SEL_O = 4'hf;  // ZERO
      CV_DATA_ALU_B_SEL_O = 3'h5;  // DMEM_RD
      CV_DATA_ALU_WR_SEL_O = 4'h0;  // STACK_REG
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_CCR_OP_O = 4'h8;  // OP_XXXXXXXX
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
    end


    // 1615: 
    // 1616: 
    // 1617: ; //////////////////////////////////////////// PSHS PSHU
    // 1618: ; //
    // 1619: PSH:
    // 1620:   decode pg1_JTA PSH   $34 ; PSHS
    // 1621:   decode pg1_AR  S     $34 ; PSHS
    // 1622: 
    // 1623:   decode pg1_JTA PSH   $36 ; PSHU
    // 1624:   decode pg1_AR  U     $36 ; PSHU
    // 1625:   
    // 1626:   STACK_PUSH      ZERO  ; Prime the decode pipeline!
    // 1627: 
    // 1628:   IF              STACK_DONE
    // 1629:   JUMP            NOP
    // 1630:   micro_op_end
    8'h3e: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'he;  // NOP
      CV_ADDR_ALU_REG_SEL_O = 4'hf;  // ZERO
      CV_MICRO_SEQ_COND_SEL_O = 4'h2;  // STACK_DONE
      CV_STACK_OP_O = 2'h2;  // STACK_OP_PUSH
    end


    // 1631:   
    // 1632: PSH_LOOP:
    // 1633:   DATA_PASS_A     STACK_REG
    // 1634:   
    // 1635:   SET_DATA_WIDTH  W_STACK_REG
    // 1636: 
    // 1637:   STACK_PUSH      AR
    // 1638:   DMEM_STORE_W
    // 1639: 
    // 1640:   IF              STACK_NEXT
    // 1641:   JUMP            PSH_LOOP
    // 1642:   micro_op_end
    8'h3f: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'h3f;  // PSH_LOOP
      CV_DATA_ALU_A_SEL_O = 4'h0;  // STACK_REG
      CV_DATA_ALU_B_SEL_O = 3'h7;  // ZERO
      CV_ADDR_ALU_REG_SEL_O = 4'h8;  // AR
      CV_DATA_ALU_OP_O = 3'h0;  // A_PLUS_B
      CV_DATA_WIDTH_SEL_O = 3'h2;  // W_STACK_REG
      CV_DATA_ALU_COND_SEL_O = 2'h0;  // ZERO_BIT
      CV_MICRO_SEQ_COND_SEL_O = 4'h3;  // STACK_NEXT
      CV_DMEM_OP_O = 2'h3;  // DMEM_OP_WR
      CV_STACK_OP_O = 2'h2;  // STACK_OP_PUSH
    end


    // 1643: 
    // 1644:   JUMP_TABLE_A_NEXT_PC
    // 1645:   micro_op_end
    8'h40: begin
      CV_MICRO_SEQ_OP_O = 3'h5;  // OP_JUMP_TABLE_A_NEXT_PC
    end


    // 1646: 
    // 1647: 
    // 1648: 
    // 1649: 
    // 1650: ; ////////////////////////////////////////////////////////////////////////////
    // 1651: 
    // 1652: 
    // 1653:   ORG  $FF
    // 1654: 
    // 1655: TRAP:
    // 1656: 
    // 1657:   JUMP            TRAP
    // 1658:   micro_op_end
    8'hff: begin
      CV_MICRO_SEQ_OP_O = 3'h1;  // OP_JUMP
      CV_MICRO_SEQ_BRANCH_ADDR_O = 8'hff;  // TRAP
    end


    // 1659: 
    default: begin
      //
      // Control Logic Defaults
      CV_MICRO_SEQ_OP_O = 3'h0;  // OP_CONTINUE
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
      CV_MICRO_SEQ_COND_SEL_O = 4'h1;  // TRUE
      CV_DMEM_OP_O = 2'h0;  // DMEM_OP_IDLE
      CV_STACK_OP_O = 2'h0;  // STACK_OP_IDLE
    end
  endcase
end

/////////////////////////////////////////////////////////////////////////////

endmodule
