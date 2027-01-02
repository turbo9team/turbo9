# Turbo9 SoC Memory Map

Every `soc_top*` wrapper has the same 64K memory map. The I/O addresses are
also in `asm/turbo9_soc_map.asm` for assembly programs and in `lib.h` under
`c_code/` for C programs. Change the map in all three places.

## Overview

| Address     | Size | Read                               | Write       |
|-------------|------|------------------------------------|-------------|
| $FFF0-$FFFF | 16   | Vectors: ROM or RAM, set by ROM_EN | RAM         |
| $FF20-$FFEF | 208  | ROM or RAM, set by ROM_EN          | RAM         |
| $FF00-$FF1F | 32   | I/O                                | I/O and RAM |
| $FC00-$FEFF | 768  | ROM or RAM, set by ROM_EN          | RAM         |
| $0000-$FBFF | 63K  | RAM                                | RAM         |

- Every write goes to RAM, even with the ROM on and even in I/O space. I/O
  reads never return the RAM underneath.
- The design needs the full 64K RAM. A smaller one would mirror I/O writes
  into low RAM.

## Boot ROM

The ROM is 512 bytes and appears twice: at $FC00-$FDFF and again at
$FE00-$FFFF, where I/O covers $FF00-$FF1F. The bootloader runs from the
lower copy, which has no I/O gap. Its vectors sit at $FDF0-$FDFF, and the
CPU reads them at $FFF0-$FFFF.

ROM_EN in SOC_CFG turns the ROM on. While it is on, keep stacks and data
below $FC00: writes land in RAM, but reads come back from the ROM.

To run with your own vectors, write them to RAM at $FFF0-$FFFF, then clear
ROM_EN from code that runs below $FC00.

## Vectors

| Address     | Vector   |
|-------------|----------|
| $FFFE-$FFFF | RESET    |
| $FFFC-$FFFD | NMI      |
| $FFFA-$FFFB | SWI      |
| $FFF8-$FFF9 | IRQ      |
| $FFF6-$FFF7 | FIRQ     |
| $FFF4-$FFF5 | SWI2     |
| $FFF2-$FFF3 | SWI3     |
| $FFF0-$FFF1 | Reserved |

See [interrupts.md](interrupts.md).

## I/O Registers

| Address     | Name         | Access | Reset | Description                        |
|-------------|--------------|--------|-------|------------------------------------|
| $FF1F       | GPI_PORT_0   | R      | pins  | Input port 0                       |
| $FF1E       | GPI_PORT_1   | R      | pins  | Input port 1                       |
| $FF1D       | GPI_PORT_2   | R      | pins  | Input port 2                       |
| $FF1C       | GPI_PORT_3   | R      | pins  | Input port 3                       |
| $FF1B       | GPI_PORT_4   | R      | pins  | Input port 4                       |
| $FF1A       | GPI_PORT_5   | R      | pins  | Input port 5                       |
| $FF18-$FF19 |              | R      | 0     | Reserved                           |
| $FF17       | GPO_PORT_0   | R/W    | $00   | Output port 0                      |
| $FF16       | GPO_PORT_1   | R/W    | $00   | Output port 1                      |
| $FF15       | GPO_PORT_2   | R/W    | $00   | Output port 2                      |
| $FF14       | GPO_PORT_3   | R/W    | $00   | Output port 3                      |
| $FF13       | GPO_PORT_4   | R/W    | $00   | Output port 4                      |
| $FF12       | GPO_PORT_5   | R/W    | $00   | Output port 5                      |
| $FF0C-$FF11 |              | R      | 0     | Reserved                           |
| $FF0B       | ACIA_STATUS  | R      | $10   | UART status                        |
| $FF0A       | ACIA_DATA    | R/W    | $00   | UART: read = receive, write = send |
| $FF07-$FF09 |              | R      | 0     | Reserved                           |
| $FF06       | RTI_CNT_CTRL | R/W    | $00   | RTI counter control and status     |
| $FF02-$FF05 | RTI_CNT      | R      | 0     | 32-bit clock count, big endian     |
| $FF01       |              | R      | 0     | Reserved                           |
| $FF00       | SOC_CFG      | R/W    | $01   | SoC configuration                  |

A hard reset resets everything. A soft reset resets everything except
SOC_CFG, so a program that turned the ROM off restarts from the RAM reset
vector. Neither one clears RAM.

### SOC_CFG ($FF00)

| Bit  | 7-1 | 0      |
|------|-----|--------|
| Name | 0   | ROM_EN |

- ROM_EN: 1 = boot ROM on, 0 = RAM everywhere outside I/O space.
- Bits 7-1 read 0 and ignore writes.

### GPI and GPO Ports

The higher port of each pair is at the even address, so a 16-bit access
handles two ports at once:

    ldd   >GPI_PORT_1   ; A = port 1, B = port 0
    std   >GPO_PORT_5   ; port 5 = A, port 4 = B

- GPI inputs go through a two clock synchronizer, one per bit. Bits that
  change together can show up one clock apart.
- GPO ports read back the last value written.
- The boot ROM writes GPO_PORT_4 as a handshake for the testbenches: $01
  when it calls the uploaded program, $02 when the program returns.

### UART ($FF0A-$FF0B)

ACIA_STATUS:

| Bit  | 7-5 | 4              | 3            | 2       | 1             | 0 |
|------|-----|----------------|--------------|---------|---------------|---|
| Name | 0   | Transmit empty | Receive full | Overrun | Framing error | 0 |

- Write ACIA_DATA only when transmit empty is 1.
- Reading ACIA_DATA clears receive full, overrun and framing error.

### RTI Counter ($FF02-$FF06)

Read $FF02 first. It latches the lower bytes, so the two halves of a 32-bit
read match. See [rti_counter.md](rti_counter.md).

## Board Connections

`fpga_arty_a7.v` and `fpga_basys_3.v` connect the ports to the boards.
Inputs and outputs are active high from the software side. Ports marked "-"
read 0 (GPI) or are not connected (GPO).

| Port       | Arty A7                    | Basys 3                   |
|------------|----------------------------|---------------------------|
| GPI_PORT_0 | -                          | -                         |
| GPI_PORT_1 | -                          | -                         |
| GPI_PORT_2 | [2:0] = btn[2:0]           | [2:0] = btnL, btnC, btnR  |
| GPI_PORT_3 | $A7 (board ID)             | $B3 (board ID)            |
| GPI_PORT_4 | [3:0] = sw[3:0]            | sw[7:0]                   |
| GPI_PORT_5 | -                          | sw[15:8]                  |
| GPO_PORT_0 | -                          | 7-segment digit 0 (right) |
| GPO_PORT_1 | -                          | 7-segment digit 1         |
| GPO_PORT_2 | -                          | 7-segment digit 2         |
| GPO_PORT_3 | -                          | 7-segment digit 3 (left)  |
| GPO_PORT_4 | [7:4] = led, [3:0] = green | led[7:0]                  |
| GPO_PORT_5 | [7:4] = red, [3:0] = blue  | led[15:8]                 |

- Red, green and blue are the Arty RGB LEDs, one bit per LED.
- 7-segment bits are {dp, g, f, e, d, c, b, a}, 1 = segment on.

| Reset | Arty A7 | Basys 3 |
|-------|---------|---------|
| Hard  | ck_rst  | btnU    |
| Soft  | btn[3]  | btnD    |

## Notes

- `turbo9_gt`, `turbo9_gts` and `turbo9_gtr` have a separate program bus
  with no I/O on it. Fetching code from $FF00-$FF1F returns ROM or RAM, not
  the registers.
