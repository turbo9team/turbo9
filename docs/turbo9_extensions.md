# Turbo9 Instruction Extensions

The Turbo9 adds 16-bit and 32-bit multiply and divide instructions to the
6809 instruction set. Their behavior follows the 68HC11 and 68HC12
instructions of the same name. They are encoded in opcode slots that are
unused on the 6809, and all of them are inherent (no operand bytes).

Each one runs in the Sequential Arithmetic Unit (SAU,
`rtl/turbo9_seq_arithmetic_unit.v`), together with the 6809 MUL and DAA.
The SAU has registered inputs and outputs, which keeps these multi-cycle
operations off the critical timing path.

## Summary

| Instr | Opcode  | Operation                      | Size           | NZVC | Origin | Turbo9 cycles | 6809 cycles |
|-------|---------|--------------------------------|----------------|------|--------|---------------|-------------|
| MUL   | $3D     | D = A * B                      | 8x8 unsigned   | oXoX | 6809   | 10            | 11          |
| EMUL  | $14     | Y:D = D * Y                    | 16x16 unsigned | XXoX | HC12   | 19            | n/a         |
| EMULS | $15     | Y:D = D * Y                    | 16x16 signed   | XXoX | HC12   | 19            | n/a         |
| IDIV  | $18     | X = D / X, D = remainder       | 16/16 unsigned | oXXX | HC11   | 21            | n/a         |
| FDIV  | $10 $19 | X = D / X, D = remainder       | 0.16 fraction  | oXXX | HC11   | 21            | n/a         |
| EDIV  | $10 $14 | Y = Y:D / X, D = remainder     | 32/16 unsigned | XXXX | HC12   | 21            | n/a         |
| IDIVS | $10 $18 | X = D / X, D = remainder       | 16/16 signed   | XXXX | HC12   | 23            | n/a         |
| EDIVS | $10 $15 | Y = Y:D / X, D = remainder     | 32/16 signed   | XXXX | HC12   | 24            | n/a         |

- NZVC: X = affected, o = unaffected. H, I, F and E are never affected.
- Turbo9 cycles count microcycles with no pipeline stalls. 6809 cycles
  count bus cycles.
- Opcodes are the Turbo9 encodings. They do not match the HC11/HC12
  opcode maps.

## Instructions

Every instruction lists its results and all four of N, Z, V and C. Where
the source architecture leaves a result undefined, the Turbo9/HC12 Spec
(or Turbo9/6809 Spec) line says so and software must not rely on it. The
Turbo9 Behavior line gives what the current implementation does, which
may change.

### MUL: 8 by 8 unsigned multiply

    D = A * B

- N = unaffected
- Z = 1 if the product is $0000
- V = unaffected
- C = bit 7 of the product (B bit 7), so B can be rounded into A

### EMUL: 16 by 16 unsigned multiply

    Y:D = D * Y

- N = MSB of the product (Y bit 15)
- Z = 1 if the product is $0000_0000
- V = unaffected
- C = bit 15 of the product (D bit 15)

### EMULS: 16 by 16 signed multiply

    Y:D = D * Y    (two's complement)

- N = MSB of the product (Y bit 15)
- Z = 1 if the product is $0000_0000
- V = unaffected
- C = bit 15 of the product (D bit 15)

### IDIV: 16 by 16 unsigned integer divide

    X = D / X
    D = remainder

- X = $FFFF on divide-by-zero
- D on divide-by-zero
  - Turbo9/HC12 Spec: undefined on divide-by-zero
  - Turbo9 Behavior: D input on divide-by-zero (subject to change)
- N = unaffected
- Z = 1 if the quotient is $0000 (0 on divide-by-zero)
- V = 0
- C = 1 if the divisor is $0000

### FDIV: 16 by 16 unsigned fractional divide

    X = D / X    (0.16 = 0.16 / 16.0)
    D = remainder

- X = $FFFF on divide-by-zero or overflow
- D on divide-by-zero or overflow
  - Turbo9/HC12 Spec: undefined on divide-by-zero or overflow
  - Turbo9 Behavior: D input on divide-by-zero or overflow (subject to change)
- N = unaffected
- Z = 1 if the quotient is $0000 (0 on divide-by-zero or overflow)
- V = 1 if X <= D (overflow: the quotient would not fit in 0.16)
- C = 1 if the divisor is $0000

### EDIV: 32 by 16 unsigned integer divide

    Y = Y:D / X
    D = remainder

- Y and D are unchanged on divide-by-zero or overflow
- N = MSB of the quotient
  - Turbo9/HC12 Spec: undefined on divide-by-zero or overflow
  - Turbo9 Behavior: MSB of the Y input on divide-by-zero or overflow
      (subject to change)
- Z = 1 if the quotient is $0000
  - Turbo9/HC12 Spec: undefined on divide-by-zero or overflow
  - Turbo9 Behavior: 1 if the Y input is $0000 on divide-by-zero or overflow
      (subject to change)
- V = 1 if the quotient is greater than $FFFF
  - Turbo9/HC12 Spec: undefined on divide-by-zero
  - Turbo9 Behavior: 1 on divide-by-zero (subject to change)
- C = 1 if the divisor is $0000

### EDIVS: 32 by 16 signed integer divide

    Y = Y:D / X    (two's complement)
    D = remainder  (sign of the dividend)

- Y and D are unchanged on divide-by-zero or overflow
- N = MSB of the quotient
  - Turbo9/HC12 Spec: undefined on divide-by-zero or overflow
  - Turbo9 Behavior: MSB of the Y input on divide-by-zero or overflow
      (subject to change)
- Z = 1 if the quotient is $0000
  - Turbo9/HC12 Spec: undefined on divide-by-zero or overflow
  - Turbo9 Behavior: 1 if the Y input is $0000 on divide-by-zero or overflow
      (subject to change)
- V = 1 if the quotient is outside -32768 to +32767
  - Turbo9/HC12 Spec: undefined on divide-by-zero
  - Turbo9 Behavior: 1 on divide-by-zero (subject to change)
- C = 1 if the divisor is $0000

### IDIVS: 16 by 16 signed integer divide

    X = D / X      (two's complement)
    D = remainder  (sign of the dividend)

- X and D are unchanged on divide-by-zero
- X and D on overflow
  - Turbo9/HC12 Spec: undefined on overflow
  - Turbo9 Behavior: unchanged on overflow (subject to change)
- N = MSB of the quotient
  - Turbo9/HC12 Spec: undefined on divide-by-zero or overflow
  - Turbo9 Behavior: MSB of the X input on divide-by-zero or overflow
      (subject to change)
- Z = 1 if the quotient is $0000
  - Turbo9/HC12 Spec: undefined on divide-by-zero or overflow
  - Turbo9 Behavior: 1 if the X input is $0000 on divide-by-zero or overflow
      (subject to change)
- V = 1 on overflow, which only happens for $8000 / $FFFF = +32768
  - Turbo9/HC12 Spec: undefined on divide-by-zero
  - Turbo9 Behavior: 1 on divide-by-zero (subject to change)
- C = 1 if the divisor is $0000

## Timing

Each instruction is one microcode word that enables the SAU and branches
to itself until the SAU reports done. One tail word (8-bit result) or two
(16-bit result pair) then write the result registers and condition codes.
The SAU's last internal states overlap the tail words.

| Instr              | SAU sequence                                         | Total |
|--------------------|------------------------------------------------------|-------|
| MUL                | start, 8 multiply steps, write                       | 10    |
| EMUL, EMULS        | start, 16 multiply steps, write high, write low      | 19    |
| IDIV, FDIV, EDIV   | start, check V/C, 16 divide steps, correct, 2 writes | 21    |
| IDIVS              | adds dividend abs and remainder sign fix             | 23    |
| EDIVS              | adds the upper-word dividend abs                     | 24    |

Unsigned divides report done during the last divide step. Signed divides
have to wait for the remainder sign fix, which costs 2 extra cycles. Cycle
counts do not depend on the operands.

## Not covered here

- DAA ($19) also runs in the SAU (4 cycles) but is standard 6809.
- CPY ($10 $1F) is a beta memory-copy instruction that uses the SAU as a
  byte counter. Its timing depends on the byte count and on memory
  stalls.
