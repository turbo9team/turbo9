# Turbo9 RTI Counter

`rtl/rti_counter.v` is a 32-bit clock counter with a real time interrupt
(RTI). Every `soc_top*` wrapper has one, and its `IRQ_O` drives the core
`IRQ_I`. One counter serves two jobs: timing code (read the count) and a
periodic interrupt (the RTI ticks on a counter bit picked by RTIR).

## Register Map

| Address     | Name | Access | Reset | Description                                  |
|-------------|------|--------|-------|----------------------------------------------|
| $FF02-$FF05 | CNT  | R      | 0     | Clock count, big endian, CNT[31:24] at $FF02 |
| $FF06       | CTRL | R/W    | $00   | Control and status                           |

### CTRL ($FF06)

| Bit  | 7     | 6     | 5     | 4     | 3    | 2    | 1    | 0    |
|------|-------|-------|-------|-------|------|------|------|------|
| Name | RTIR3 | RTIR2 | RTIR1 | RTIR0 | RTIF | RTIE | CNTC | CNTE |

- CNTE (counter enable): 1 = count every clock, 0 = pause. Pausing also
  stops the RTI.
- CNTC (counter clear): write 1 to clear CNT. Not a register, reads 0.
- RTIE (RTI enable): IRQ_O = RTIF & RTIE.
- RTIF (RTI flag): set on each RTI tick. Write 1 to clear, writing 0 has no
  effect. If a tick and a clear land on the same clock, the tick wins, so
  no tick is lost.
- RTIR[3:0] (RTI rate): picks the tick period, see the table below.

Reset leaves the counter paused at 0 with the RTI off.

## RTI Rate

The tick period is 2^n clocks. The steps are x4 at the ends and x2 over the
range most systems use for a periodic tick.

| RTIR    | 0       | 1       | 2       | 3       | 4       | 5       | 6       | 7       |
|---------|---------|---------|---------|---------|---------|---------|---------|---------|
| Clocks  | 2^9     | 2^11    | 2^13    | 2^15    | 2^17    | 2^18    | 2^19    | 2^20    |
| 50 MHz  | 10.24us | 40.96us | 163.8us | 655.4us | 2.621ms | 5.243ms | 10.49ms | 20.97ms |
| 500 MHz | 1.024us | 4.096us | 16.38us | 65.54us | 262.1us | 524.3us | 1.049ms | 2.097ms |

| RTIR    | 8       | 9       | 10      | 11      | 12      | 13      | 14      | 15      |
|---------|---------|---------|---------|---------|---------|---------|---------|---------|
| Clocks  | 2^21    | 2^22    | 2^23    | 2^24    | 2^26    | 2^28    | 2^30    | 2^32    |
| 50 MHz  | 41.94ms | 83.89ms | 167.8ms | 335.5ms | 1.342s  | 5.369s  | 21.47s  | 85.90s  |
| 500 MHz | 4.194ms | 8.389ms | 16.78ms | 33.55ms | 134.2ms | 536.9ms | 2.147s  | 8.590s  |

- The tick is the falling edge of counter bit n-1, so ticks land on
  CNT = k * 2^n. After a CNTC the first tick is a full period away.
- RTIR 15 ticks when CNT wraps from $FFFFFFFF to 0, so it doubles as a
  counter overflow flag.

## Reading the Counter

A read of $FF02 returns CNT[31:24] and latches CNT[23:0]. $FF03-$FF05 then
read the latch, so the two halves of a 32-bit read always match:

    ldd   >$FF02        ; CNT[31:16], latches CNT[23:0]
    ldx   >$FF04        ; CNT[15:0] from the latch

- The counter keeps running. There is no need to pause it to read it.
- On a 16-bit bus $FF02 and $FF03 are read in one access and both come
  from the live count. On an 8-bit bus $FF03 comes from the latch. Both
  give the same result.
- A read of $FF03-$FF05 without a $FF02 read first returns the value from
  the last $FF02 read. With TURBO9_RTL_MIN_RESET the latch is not reset.
- There is one latch. An interrupt handler that reads CNT between the two
  halves of a main code read corrupts that read.

## Clearing RTIF

In the handler, write CTRL back to itself. RTIF reads 1, so it is cleared,
and CNTC reads 0, so the count is not:

    irq_isr:
      lda   >$FF06
      sta   >$FF06      ; clear RTIF
      ...
      rti

Main code that changes other CTRL bits should write RTIF as 0, so a tick
that is pending is not thrown away:

    lda   >$FF06
    anda  #$F7          ; keep RTIF
    ora   #$04          ; RTIE on
    sta   >$FF06

## Shared Counter Caveats

- CNTE = 0 pauses the RTI as well as the count.
- CNTC moves the RTI phase. Code that clears the counter to time something
  also restarts the RTI period.
- Changing RTIR can give one early tick. Write the new rate with CNTC = 1
  (and RTIF = 1) to start clean, since CNTC also resets the tick edge
  detect.

## Examples

Time a block of code (the count includes the STA and the first LDD):

    lda   #$03          ; CNTC | CNTE: clear and run
    sta   >$FF06
    ...                 ; code to time
    ldd   >$FF02        ; CNT[31:16]
    ldx   >$FF04        ; CNT[15:0]

A 10 ms tick at 50 MHz (RTIR 6, 2^19 clocks = 10.49 ms):

    lda   #$6F          ; RTIR 6 | RTIF | RTIE | CNTC | CNTE
    sta   >$FF06
    andcc #$EF          ; unmask IRQ
