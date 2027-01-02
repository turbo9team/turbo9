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
; Copyright (c) 2020-2027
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
; Description: SoC memory map and I/O register equates, included by every
; program that touches the I/O. Must match the map in rtl/soc_top*.v
;
; ////////////////////////////////////////////////////////////////////////////
; History:
; 01.01.2027 - Kevin Phillipson
;   File created
;
; ////////////////////////////////////////////////////////////////////////////
; [TURBO9_HEADER_END]

; //////////// Memory Map
;
;
; Boot ROM (Vector Table): FFFF - FFF0
;
; FFFE : FFFF  RESET_VECTOR
; FFFC : FFFD  NMI_VECTOR
; FFFA : FFFB  SWI_VECTOR
; FFF8 : FFF9  IRQ_VECTOR
; FFF6 : FFF7  FIRQ_VECTOR
; FFF4 : FFF5  SWI2_VECTOR
; FFF2 : FFF3  SWI3_VECTOR
; FFF0 : FFF1  RESERVED_VECTOR
;
;
; I/O Space: FF1F - FF00
;
;                          {   fpga_arty_a7.v  } {   fpga_basys_3.v  }
GPI_PORT_0   equ $FF1F ;r  {4'h0,          4'h0} {4'h0,          4'h0}
GPI_PORT_1   equ $FF1E ;r  {4'h0,          4'h0} {4'h0,          4'h0}
GPI_PORT_2   equ $FF1D ;r  {4'h0, 1'b0,btn[2:0]} {4'h0, 1'b0,btn{LCR}}
GPI_PORT_3   equ $FF1C ;r  {4'hA,          4'h7} {4'hB,          4'h3}
GPI_PORT_4   equ $FF1B ;r  {4'h0,       sw[3:0]} {            sw[7:0]}
GPI_PORT_5   equ $FF1A ;r  {4'h0,          4'h0} {           sw[15:8]}
;reserved    equ $FF19
;reserved    equ $FF18
;
;                          {    fpga_arty_a7.v    } {  fpga_basys_3.v  }
GPO_PORT_0   equ $FF17 ;rw {      4'h0,       4'h0} {seg0_dp, seg0[6:0]}
GPO_PORT_1   equ $FF16 ;rw {      4'h0,       4'h0} {seg1_dp, seg1[6:0]}
GPO_PORT_2   equ $FF15 ;rw {      4'h0,       4'h0} {seg2_dp, seg2[6:0]}
GPO_PORT_3   equ $FF14 ;rw {      4'h0,       4'h0} {seg3_dp, seg3[6:0]}
GPO_PORT_4   equ $FF13 ;rw {  led[3:0], led_g[3:0]} {          led[7:0]}
GPO_PORT_5   equ $FF12 ;rw {led_r[3:0], led_b[3:0]} {         led[15:8]}
;reserved    equ $FF11
;reserved    equ $FF10
;
;reserved    equ $FF0F
;reserved    equ $FF0E
;reserved    equ $FF0D
;reserved    equ $FF0C
ACIA_STATUS  equ $FF0B ;r
ACIA_DATA    equ $FF0A ;rw ACIA_RX_DATA/ACIA_TX_DATA
;reserved    equ $FF09
;reserved    equ $FF08
;reserved    equ $FF07
RTI_CNT_CTRL equ $FF06 ;rw
RTI_CNT_B0   equ $FF05 ;r  RTI_CNT[ 7: 0] (latch)
RTI_CNT_B1   equ $FF04 ;r  RTI_CNT[15: 8] (latch)
RTI_CNT_B2   equ $FF03 ;r  RTI_CNT[23:16] (live / latch)
RTI_CNT      equ $FF02 ;r  RTI_CNT[31:24] (enable latch)
;reserved    equ $FF01
SOC_CFG      equ $FF00 ;rw 7'd0,ROM_EN
;
; Boot ROM (RAM overlay when enabled): FFEF - FC00
;
; General RAM: FBFF - 0000
;
