# Turbo9 SoC Timer and GPIO

An HC11-style 16-bit timer, cleaned up into identical channels (the HC12 TIM
shape), plus an 8-bit GPIO port with a data direction register. Timer channels
can drive or sample the GPIO pins.

## Overview

- TCNT: free-running 16-bit up counter, prescale /1 to /128.
- 4 identical channels, TC0-TC3. Each is output compare (OC) or input
  capture (IC), set by one bit.
- OC: TCx == TCNT sets the channel flag and can set, clear or toggle a pin.
- IC: a pin edge copies TCNT into TCx and sets the channel flag.
- TOF: set when TCNT wraps $FFFF -> $0000.
- One flag register (write 1 to clear), one mask register, one IRQ output.
- Channels 0-3 connect to GPIO bits 3-0 or bits 7-4, picked by one bit.

## Memory Map

| Address | Name  | Access | Reset | Description                         |
| ------- | ----- | ------ | ----- | ----------------------------------- |
| FF0A    | PORTA | R/W    | $00   | GPIO data                           |
| FF0B    | DDRA  | R/W    | $00   | GPIO direction, 1 = output          |
| FF0C-0F | -     | -      | -     | Reserved, reads $00                 |
| FF10    | TCNTH | R      | $00   | Counter, high byte                  |
| FF11    | TCNTL | R      | $00   | Counter, low byte                   |
| FF12    | TCTL  | R/W    | $00   | [7] PSEL, [2:0] PR                  |
| FF13    | TIOS  | R/W    | $00   | [3:0] IOSx, 1 = OC, 0 = IC          |
| FF14    | TFLG  | R/W1C  | $00   | [7] TOF, [3:0] CxF                  |
| FF15    | TMSK  | R/W    | $00   | [7] TOI, [3:0] CxI                  |
| FF16    | TACT  | R/W    | $00   | 2 bits per channel, pin action/edge |
| FF17    | -     | -      | -     | Reserved, reads $00                 |
| FF18-19 | TC0   | R/W    | $FFFF | Channel 0 compare/capture           |
| FF1A-1B | TC1   | R/W    | $FFFF | Channel 1 compare/capture           |
| FF1C-1D | TC2   | R/W    | $FFFF | Channel 2 compare/capture           |
| FF1E-1F | TC3   | R/W    | $FFFF | Channel 3 compare/capture           |

16-bit registers are big endian (high byte at the even address), so LDD/STD
work. Unused bits read 0. The I/O space grows from FF00-FF09 to FF00-FF1F.

## Registers

### TCTL

| Bit | Name | Description                                              |
| --- | ---- | -------------------------------------------------------- |
| 7   | PSEL | Pin select. 0: channel x uses PA[x]. 1: uses PA[x+4].    |
| 2:0 | PR   | Prescale. TCNT counts every 2^PR clocks (/1 to /128).    |

PR can be written at any time. A write restarts the prescale counter, and
TCNT keeps its value (no jump).

At 50 MHz (the FPGA SoC clock):

| PR       | 0      | 1      | 2      | 3      | 4      | 5      | 6      | 7      |
| -------- | ------ | ------ | ------ | ------ | ------ | ------ | ------ | ------ |
| Divide   | /1     | /2     | /4     | /8     | /16    | /32    | /64    | /128   |
| Tick     | 20ns   | 40ns   | 80ns   | 160ns  | 320ns  | 640ns  | 1.28us | 2.56us |
| TOF rate | 1.31ms | 2.62ms | 5.24ms | 10.5ms | 21.0ms | 41.9ms | 83.9ms | 168ms  |

### TIOS

IOSx = 1 makes channel x an output compare, 0 an input capture.

### TFLG and TMSK

| Bit | TFLG | TMSK | Set by                                |
| --- | ---- | ---- | ------------------------------------- |
| 7   | TOF  | TOI  | TCNT wraps $FFFF -> $0000             |
| 3:0 | CxF  | CxI  | OC: compare match. IC: capture.       |

- Writing 1 to a TFLG bit clears it, writing 0 does nothing. Clear with
  `LDA #mask / STA TFLG`. A read-modify-write (LDA TFLG / ORA / STA TFLG)
  writes back every set flag and clears them all.
- If a set and a clear hit the same clock, the set wins (no lost events).
- IRQ_O = |(TFLG & TMSK), a level. It drives the CPU IRQ input.

### TACT

Two bits per channel: [7:6] ch3, [5:4] ch2, [3:2] ch1, [1:0] ch0. The meaning
depends on IOSx.

| ACTx | OC (IOSx = 1)            | IC (IOSx = 0)  |
| ---- | ------------------------ | -------------- |
| 00   | Pin not connected        | Capture off    |
| 01   | Toggle pin on match      | Rising edge    |
| 10   | Clear pin on match       | Falling edge   |
| 11   | Set pin on match         | Either edge    |

An OC channel always sets its flag on a match, whatever ACTx is. A channel
with ACTx = 00 in OC mode is a pure software timer.

### TC0-TC3

- OC: the compare value. Reset is $FFFF.
- IC: the captured TCNT value. Writable, but the next capture overwrites it.

## Behavior

### Counter

- TCNT resets to $0000 and counts up on every prescale tick, forever.
- It is read only. Writes are ignored.

### Output Compare

- On the tick where TCNT becomes equal to TCx, CxF sets. A match fires once,
  even if TCNT sits at that value for 2^PR clocks.
- If ACTx != 00, the match also sets, clears or toggles the channel's PORTA
  bit, and forces that pin to drive (DDRA is ignored, its bit is not
  changed). This is the HC12 rule.
- The timer acts on the PORTA data bit itself, so software sets the starting
  level by writing PORTA, and reading PORTA shows the current level. If a
  CPU write to PORTA and a match hit the same bit in the same clock, the
  match wins.

### Input Capture

- Each channel watches its pin through the GPIO input synchronizer. On the
  selected edge, TCx <= TCNT and CxF sets.
- The pin is sampled whatever DDRA says, so a channel can time a signal the
  SoC is driving.
- The capture happens one sync delay (2 clocks) after the pin edge. Pulse
  widths and periods (the difference of two captures) are exact.

### 16-bit Access on an 8-bit Bus

The 8-bit bus SoCs (turbo9, GT, GTR) read and write a 16-bit register as two
byte accesses. The 16-bit bus SoCs (S, GTS, R) do LDD/STD in one access and
need none of this.

- Read: a high-byte read of TCNT or TCx latches that register's low byte. The
  next low-byte timer read returns the latched byte, then the latch clears.
  So LDD TCNT returns a consistent 16-bit value. Read the high byte first.
- Write: a high-byte write of TCx turns off that channel's compare until its
  low byte is written. So STD TCx never matches on half a value. Write the
  high byte first (STD does).

## Example: Periodic Interrupt

TCx += period gives a tick with no drift, and IRQ latency does not add up.

```
PERIOD  EQU   50000         ; 1 ms at 50 MHz, PR = 0

INIT    LDA   #$01
        STA   TIOS          ; ch0 = OC
        LDD   TCNT
        ADDD  #PERIOD
        STD   TC0           ; first match 1 ms from now
        LDA   #$01
        STA   TFLG          ; clear any old C0F
        STA   TMSK          ; enable C0I
        ANDCC #$EF          ; enable IRQ

ISR     LDD   TC0
        ADDD  #PERIOD
        STD   TC0           ; next match
        LDA   #$01
        STA   TFLG          ; clear C0F, drops IRQ
        RTI
```

A square wave on PA0 is the same code with TACT = $01 (toggle). A pulse
width measure is IC on rising, then falling (or ACTx = 11), and subtracts
the two captures.

## GPIO Port

- PORTA write: sets the output data. PORTA read: DDRA bit 1 returns the
  data bit, DDRA bit 0 returns the synced pin.
- A pin drives when its DDRA bit is 1, or when an OC channel with ACTx != 00
  owns it.
- Inputs go through a 2-flop synchronizer per bit (8 single-bit syncs, not a
  bus sync).
- SoC ports: GPIO_I[7:0], GPIO_O[7:0], GPIO_OE_O[7:0]. The tristate buffer
  lives in fpga_top (Arty PMOD JA), so soc_top has no inout.
- The existing GPO (FF00) and GPI (FF01) ports stay as they are (LEDs,
  switches and buttons).

## Differences from the HC11 (A8)

| HC11                                         | Turbo9                                |
| -------------------------------------------- | ------------------------------------- |
| 5 OC + 3 IC, fixed                           | 4 channels, each OC or IC (TIOS)      |
| OC1 can drive 5 pins (OC1M/OC1D)             | Dropped                               |
| Fixed pins on Port A                         | PA[3:0] or PA[7:4] (PSEL)             |
| PR /1 /4 /8 /16, write in first 64 cycles    | /1 to /128, write any time            |
| RTI (RTR1:0, RTIF, RTII)                     | Dropped, use OC with TCx += period    |
| Pulse accumulator, COP, DDRA7 in timer regs  | Dropped                               |
| CFORC (force compare)                        | Dropped, write PORTA to set the level |
| TCNT held at $FFFF in reset, no first TOF    | TCNT resets to $0000                  |
| Read freeze and write inhibit for 1 cycle    | Until the matching low-byte access    |
| One vector per source                        | One IRQ, software reads TFLG          |
| TFLG1/TFLG2, TMSK1/TMSK2, TCTL1/TCTL2        | One TFLG, one TMSK, one TACT          |

## Cost

About 130 timer flops: TCNT 16, prescale 7, PR 3, PSEL 1, TIOS 4, TACT 8,
TC 64, flags 5, mask 5, low-byte latch 8 + 1, compare inhibit 4, IC edge 4.

GPIO adds 32: PORTA 8, DDRA 8, input sync 16.
