; [TURBO9_HEADER_START]
; ////////////////////////////////////////////////////////////////////////////
;                          Turbo9 Microprocessor IP
; ////////////////////////////////////////////////////////////////////////////
; Website: www.turbo9.org
; Contact: team[at]turbo9[dot]org
; ////////////////////////////////////////////////////////////////////////////
; [TURBO9_LICENSE_START]
; BSD-1-Clause
;
; Copyright (c) 2020-2023
; Kevin Phillipson
; Michael Rywalt
; All rights reserved.
;
; Redistribution and use in source and binary forms, with or without
; modification, are permitted provided that the following conditions are met:
;
; 1. Redistributions of source code must retain the above copyright notice,
;    this list of conditions and the following disclaimer.
;
; THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
; AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
; IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
; ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDERS AND CONTRIBUTORS BE
; LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
; CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
; SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
; INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
; CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
; ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
; POSSIBILITY OF SUCH DAMAGE.
; [TURBO9_LICENSE_END]
; ////////////////////////////////////////////////////////////////////////////
; Engineer: Kevin Phillipson
; Description: Template assemply program used by the DV testbench
;
; ////////////////////////////////////////////////////////////////////////////
; History:
; 07.14.2023 - Kevin Phillipson
;   File header added
;
; ////////////////////////////////////////////////////////////////////////////
; [TURBO9_HEADER_END]

; ////////////////////////////////////////////////////////////////////////////
;                       Turbo9 / 6809 testbench program
; ////////////////////////////////////////////////////////////////////////////


; //////////// Memory Map
;
;
; Boot ROM (Vector Table): FFFF - FFF0
;
; FFFE : FFFF   RESET_VECTOR
; FFFC : FFFD   NMI_VECTOR
; FFFA : FFFB   SWI_VECTOR
; FFF8 : FFF9   IRQ_VECTOR
; FFF6 : FFF7   FIRQ_VECTOR
; FFF4 : FFF5   SWI2_VECTOR
; FFF2 : FFF3   SWI3_VECTOR
; FFF0 : FFF1   RESERVED_VECTOR
;
;
; I/O Space: FF09 - FF00
;
; FF09          ROM_ENABLE        (read)  /  ROM_ENABLE   (write)
; FF08          RTI_CNT_CTRL      (read)  /  RTI_CNT_CTRL (write)
; FF04 : FF07   RTI_CNT[31:0]     (read, FF04 latches FF05-FF07)
; FF03          ACIA_STATUS       (read)
; FF02          ACIA_RX_DATA      (read)  /  ACIA_TX_DATA (write)
; FF01          GPI PORT          (read)
; FF00          GPO PORT          (read)  /  GPO_PORT    (write)
;
;
; Boot ROM (RAM overlay when enabled): FFEF - FC00
;
;
; General RAM: FBFF - 0000
;


rti_cnt_ctrl  equ $ff08
gpo_port      equ $ff00

  org  $f800
image_start:

; ////////////////////////////////////////////////////////////////////////////
;                    Testbench Program Start (S Stack Pointer)
; ////////////////////////////////////////////////////////////////////////////
start_s_ptr:

  ; initalize gpo_port[7:0] = 8'h00
  clr   >gpo_port

  ; Delay a few cycles
  nop
  nop

  ; set start flag (gpo_port[0] = 1'b1)
  inc   >gpo_port

  ; Use S as stack pointer
  lds   #init_stack_data
  puls  pc,u,y,x,dp,b,a,cc ; pulling PC will jump to code_under_test


; ////////////////////////////////////////////////////////////////////////////
;                    Testbench Program Start (U Stack Pointer)
; ////////////////////////////////////////////////////////////////////////////
start_u_ptr:

  ; initalize gpo_port[7:0] = 8'h00
  clr   >gpo_port

  ; Delay a few cycles
  nop
  nop

  ; set start flag (gpo_port[0] = 1'b1)
  inc   >gpo_port

  ; Use U as stack pointer
  ldu   #init_stack_data
  pulu  pc,s,y,x,dp,b,a,cc ; pulling PC will jump to code_under_test


; ////////////////////////////////////////////////////////////////////////////
;                     Testbench Program Done (S Stack Pointer)
; ////////////////////////////////////////////////////////////////////////////
done_s_ptr
  pshs  pc,u,y,x,dp,b,a,cc

  ; set done flag (gpo_port[1] = 1'b1)
  inc   >gpo_port

done_s_ptr_loop:
  nop   ; make the PC change in sim model
  bra   done_s_ptr_loop


; ////////////////////////////////////////////////////////////////////////////
;                     Testbench Program Done (U Stack Pointer)
; ////////////////////////////////////////////////////////////////////////////
done_u_ptr
  pshu  pc,s,y,x,dp,b,a,cc

  ; set done flag (gpo_port[1] = 1'b1)
  inc   >gpo_port

done_u_ptr_loop:
  nop   ; make the PC change in sim model
  bra   done_u_ptr_loop


; ////////////////////////////////////////////////////////////////////////////
;                           Testbench Interrupt Handlers
; ////////////////////////////////////////////////////////////////////////////
interrupt_handler_reserved:
  ldb   #$F0
  bra   interrupt_handler_done
interrupt_handler_swi3:
  ldb   #$F2
  bra   interrupt_handler_done
interrupt_handler_swi2:
  ldb   #$F4
  bra   interrupt_handler_done
interrupt_handler_firq:
  ldb   #$F6
  bra   interrupt_handler_done
interrupt_handler_rti_irq:
  lda   >rti_cnt_ctrl
  sta   >rti_cnt_ctrl ; clear RTIF
interrupt_handler_irq:
  ldb   #$F8
  bra   interrupt_handler_done
interrupt_handler_swi:
  ldb   #$FA
  bra   interrupt_handler_done
interrupt_handler_nmi:
  ldb   #$FC
  ;bra   interrupt_handler_done
interrupt_handler_done:
  lda   >interrupt_count
  inca
  sta   >interrupt_count
  pshu  pc,s,y,x,dp,b,a,cc  ; U = data block, B = int vec, A = int count
  rti
interrupt_count:
  fcb   $00

; ////////////////////////////////////////////////////////////////////////////
;                             Code Under Test
; ////////////////////////////////////////////////////////////////////////////
code_under_test:

; replace the following with code to test
  jmp   done_s_ptr

  org code_under_test_mid-128+2
code_under_test_br_bwd
; the maximum range for branching backward
  inca
  jmp   done_s_ptr

  org code_under_test_mid-128+3
code_under_test_idx_pc8_bwd
; the maximum range for pc8 index backward

  org   (code_under_test+data_block_end)/2
code_under_test_mid
; a midpoint in the code/data block
  beq   code_under_test_br_bwd
  jmp   done_s_ptr

  org code_under_test_mid+127+2
code_under_test_br_fwd
; the maximum range for branching forward
  incb
  jmp   done_s_ptr

  org code_under_test_mid+127+3
code_under_test_idx_pc8_fwd
; the maximum range for pc8 index forward


; ////////////////////////////////////////////////////////////////////////////
;                               Data Block
; ////////////////////////////////////////////////////////////////////////////

data_addr:
  fcb $7f


  org  stack_end-1
data_block_last_byte:
  org  stack_end
data_block_end:

; ////////////////////////////////////////////////////////////////////////////
;                            Stack (128 bytes)
; ////////////////////////////////////////////////////////////////////////////
; Used to load initial state and save run-time data for code under test
; and save the processor state after code under test complete

  org  io_block-128
stack_end:

  org  io_block-12
init_stack_data:
init_cc:
  fcb   $78   ;cc
init_a:
  fcb   $67   ;a
init_b:
  fcb   $56   ;b
init_dp:
  fcb   data_addr/$100  ;dp
init_x:
  fdb   $3443 ;x
init_y:
  fdb   $2332 ;y
init_u_s:
  fdb   data_block_end ;u or s
init_pc:
  fdb   code_under_test ;pc

; ////////////////////////////////////////////////////////////////////////////
;                           I/O Block  (240 bytes)
; ////////////////////////////////////////////////////////////////////////////
  org $ff00
io_block:

; ////////////////////////////////////////////////////////////////////////////
;                         reset / interrupt vector 
; ////////////////////////////////////////////////////////////////////////////
  org  $fff0
vector_table:

reserved_vector:
  fdb interrupt_handler_reserved
swi3_vector:
  fdb interrupt_handler_swi3
swi2_vector:
  fdb interrupt_handler_swi2
firq_vector:
  fdb interrupt_handler_firq
irq_vector:
  fdb interrupt_handler_irq
swi_vector:
  fdb interrupt_handler_swi
nmi_vector:
  fdb interrupt_handler_nmi
reset_vector:
  fdb start_s_ptr

