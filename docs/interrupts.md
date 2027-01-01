# Turbo9 Interrupts

The Turbo9 implements the full 6809 interrupt set: RESET, NMI, FIRQ, IRQ,
SWI, SWI2, SWI3, CWAI and SYNC. Vectors, stack frames, priority and the
CC updates match the 6809. The differences are in the pins and the timing:
the Turbo9 is pipelined and not cycle exact, and it has no BA/BS bus
status pins.

Interrupt requests are handled by `rtl/turbo9_interrupt_ctrl.v`. Entry and
exit run in microcode (`rtl/urtl/turbo9_urtl.asm`): every interrupt,
including RESET and the SWIs, goes through the same INTERRUPT routine at
microcode address $00.

## Summary

| Source | Vector | Priority | Masked by            | Stacked      | E | Sets I | Sets F |
|--------|--------|----------|----------------------|--------------|---|--------|--------|
| RESET  | $FFFE  | 1        | none                 | nothing      | 1 | yes    | yes    |
| NMI    | $FFFC  | 2        | before S initialized | entire state | 1 | yes    | yes    |
| FIRQ   | $FFF6  | 3        | F                    | PC, CC       | 0 | yes    | yes    |
| IRQ    | $FFF8  | 4        | I                    | entire state | 1 | yes    | no     |
| SWI    | $FFFA  | n/a      | none                 | entire state | 1 | yes    | yes    |
| SWI2   | $FFF4  | n/a      | none                 | entire state | 1 | no     | no     |
| SWI3   | $FFF2  | n/a      | none                 | entire state | 1 | no     | no     |

- Priority applies to the hardware lines only (1 = highest). The SWIs are
  instructions, so they run when they are executed.
- Entire state is PC, U, Y, X, DP, B, A, CC (12 bytes), pushed on S in that
  order. E is set in the CC that gets stacked.
- RTI pulls CC first. If E = 1 it pulls the entire state, otherwise only
  the PC (the FIRQ frame).

## Overview

### Pins

    IRQ_I, FIRQ_I, NMI_I    active high, synchronous to CLK_I

- Turbo9 Behavior: the pins are active high and must be synchronous to
  CLK_I. The 6809 pins are active low and asynchronous. Add a
  synchronizer outside the core for an asynchronous source.
- In the `soc_top*` wrappers IRQ comes from the RTI counter (see
  [rti_counter.md](rti_counter.md)). FIRQ and NMI are tied to 0.

### When an interrupt is taken

- A request is registered one clock after the pin changes.
- Requests are only taken at an instruction boundary (the microcode word
  that starts the next instruction). Instructions are never cut short.
- The I and F masks are applied to the CC as it will be after the current
  instruction. An ANDCC #$EF lets a pending IRQ in at the very next
  boundary, and an ORCC #$10 blocks it at that boundary.
- When several lines are active at a boundary, the highest priority one
  is taken. The others are seen again at the next boundary, normally
  inside the handler, where the new I/F masks apply.
- IRQ and FIRQ are levels and are not latched. Hold the line until the
  handler clears the source. A pulse that ends before a boundary is lost.
- NMI is a rising edge and is latched (see NMI).

### Entry sequence

1. Set E (FIRQ: clear E) and push the frame on S.
2. Fetch the 16-bit vector.
3. Set I, and set F for NMI, FIRQ and SWI.
4. Load the PC from the vector and start the handler.

- Turbo9 Behavior: entry takes one more microcycle than the minimum,
  for the JTB word that picks the next step after the push.
- Turbo9 cycle counts are not cycle exact to the 6809 and are not listed
  yet.

## Reset

    RST_I high  ->  vector $FFFE

- Reset runs the INTERRUPT routine with an empty push list, so nothing is
  stacked.
- CC: I = 1, F = 1, E = 1.
  - 6809 Spec: I and F set, the rest undefined
  - Turbo9 Behavior: E = 1. With `TURBO9_RTL_MIN_RESET` the other CC bits
    are not reset (undefined, as on the 6809). Otherwise they reset to 0.
- DP = $00. A, B, X, Y, U, S are reset to 0, or not reset with
  `TURBO9_RTL_MIN_RESET`.
- NMI is disarmed until the first write to S.

## IRQ

    IRQ_I high and I = 0  ->  vector $FFF8

- Stacks the entire state with E = 1, then sets I.
- F is unchanged, so a FIRQ or an NMI can still interrupt the IRQ handler.
- Level sensitive. A new IRQ is taken after RTI if the line is still high.

## FIRQ

    FIRQ_I high and F = 0  ->  vector $FFF6

- Stacks only PC and CC with E = 0, then sets I and F.
- The handler must save any other register it uses.
- Level sensitive, same as IRQ.
- Higher priority than IRQ: when both are active at a boundary, FIRQ is
  taken.

## NMI

    rising edge on NMI_I, NMI armed  ->  vector $FFFC

- Stacks the entire state with E = 1, then sets I and F.
- NMI ignores I and F. An NMI can interrupt any handler, including another
  NMI.
- Edge triggered and latched. A 1-clock pulse is enough. The request
  stays pending until it is taken.
- Several edges while one NMI is pending count as one.
- An edge in the same clock as the pending NMI is taken stays pending,
  so it is not lost.
- Arming: NMI is disarmed by reset and armed by the first write to S
  (for example LDS). Edges before arming are dropped, not held.
  - 6809 Spec: NMI is disabled after reset until S is loaded. The reset
    flowchart arms NMI on an MPU write to S.
  - Turbo9 Behavior: any write to S arms it, even one that writes the
    same value. The NMI mask is internal: it is not part of CC and is
    never stacked.

## SWI, SWI2, SWI3

    SWI   $3F      ->  vector $FFFA
    SWI2  $10 $3F  ->  vector $FFF4
    SWI3  $11 $3F  ->  vector $FFF2

- Each one stacks the entire state with E = 1. The stacked PC is the
  address after the instruction.
- SWI sets I and F. SWI2 and SWI3 leave I and F unchanged.
- No CC bits are tested. The SWIs always execute.
- They use the same INTERRUPT routine as the hardware lines.

## CWAI

    CWAI #imm    $3C

    CC = CC AND imm
    E  = 1
    push the entire state on S
    wait for an unmasked interrupt

- The AND with imm lets software clear I and/or F (for example
  CWAI #$AF clears both) before it waits.
- The state is stacked before the wait, so the wake skips the push and
  goes straight to the vector fetch. This gives the fastest response of
  any interrupt.
- Wakes on an unmasked request: NMI (armed), FIRQ with F = 0, or IRQ with
  I = 0. Masked lines are ignored and the wait continues.
- The wake loads the vector and sets I/F for the line that woke it. The
  stacked frame always has E = 1, so RTI pulls the entire state, even for
  a FIRQ.
- Turbo9 Behavior: a 1-clock unmasked IRQ/FIRQ pulse during the wait is
  taken. The 6809 spec only says to hold the line until the handler
  clears it.

## SYNC

    SYNC    $13

    wait for any interrupt line
    unmasked: take the interrupt (stacked PC = the instruction after SYNC)
    masked:   continue with the next instruction

- Wakes on any line, masked or not: IRQ_I high, FIRQ_I high, or a pending
  NMI. An NMI edge before arming is dropped and does not wake SYNC.
- After the wake, the masks decide. An unmasked line is taken as a
  normal interrupt. A masked line just ends the wait, which makes SYNC a
  fast way to sync to an external event with interrupts off.
- Short pulses:
  - 6809 Spec: a 1-cycle pulse releases SYNC. Hold IRQ/FIRQ for 3 cycles
    to guarantee service, otherwise execution continues with the next
    instruction.
  - Turbo9 Behavior: a 1-clock IRQ/FIRQ pulse releases SYNC and continues
    with the next instruction. 2 clocks or more is serviced if unmasked.
    An armed NMI pulse of any length is serviced (latched).
- Turbo9 Behavior: there are no BA/BS pins, so the SYNC state is not
  signaled on the bus, and the bus is not tristated while waiting.
