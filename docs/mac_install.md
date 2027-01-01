# Turbo9 on macOS

How to set up a Mac to simulate the Turbo9 and rebuild its assembly and
microcode. It works on Apple Silicon and Intel Macs.

> **Status:** macOS support is in progress. The tools below install and
> run, but a few repo scripts still assume Linux. See
> [Known Issues](#known-issues). This page is updated as they are fixed.

## What You Need

| Tool | Version | Used for |
|------|---------|----------|
| Xcode Command Line Tools | any recent | `git`, `make`, `cc` |
| [Homebrew](https://brew.sh) | any recent | installing the rest |
| [Icarus Verilog](https://github.com/steveicarus/iverilog) | 13.0 (12.0 also works) | simulation |
| [LWTOOLS](http://www.lwtools.ca/) | 4.x | `lwasm`, the 6809 assembler |
| A waveform viewer | optional | viewing `.vcd` dumps |

## Install

1. Install the Xcode Command Line Tools (skip this if `git --version`
   already works):

   ```sh
   xcode-select --install
   ```

2. Install Homebrew if you don't have it. Follow the one-line installer at
   [brew.sh](https://brew.sh).

3. Install Icarus Verilog and LWTOOLS:

   ```sh
   brew install icarus-verilog lwtools
   ```

   Homebrew marks `lwtools` as deprecated: the 4.25 source on lwtools.ca
   no longer matches the file Homebrew first packaged, and upstream has
   not confirmed why. The bottle Homebrew installs was built from the
   original file. Homebrew plans to disable the formula on 2027-09-18;
   after that, build LWTOOLS from source (`make && sudo make install`).

4. Check the versions:

   ```sh
   iverilog -V 2>&1 | head -1     # Icarus Verilog version 13.0 ...
   lwasm --version
   ```

   Keep the `2>&1`. Without it, `head` closes the pipe early and
   `iverilog` prints harmless "Unable to get version" lines.

5. Check that Icarus compiles and runs:

   ```sh
   printf 'module t; initial $display("Hello, World"); endmodule\n' > /tmp/t.v
   iverilog -o /tmp/t.vvp /tmp/t.v && vvp /tmp/t.vvp     # Hello, World
   ```

## Get the Repo

```sh
git clone https://github.com/turbo9team/turbo9.git
cd turbo9
```

## Check the Install

Run the FPGA bench. It boots the SoC from its ROM, uploads a small program
over the UART and prints the console output:

```sh
cd sim
./run_iv_fpga.sh
```

A good run ends with `Bench PASS!`. Then run one DV testcase:

```sh
./run_iv_dv.sh --test=tc_dv_dir_instr
```

A good run ends with `Run summary: PASS`. `./run_iv_dv.sh --help` lists
every testcase and option.

## Viewing Waveforms

Add `--plusarg=dump` to a DV run to write `<testcase>.vcd` in the run
directory.

- **GTKWave** is not in Homebrew. Build it from source
  ([gtkwave.github.io](https://gtkwave.github.io/gtkwave/)) if you want
  the saved signal layouts in `sim/*.gtkw`.
- **Surfer** is in Homebrew and opens `.vcd` files directly:

  ```sh
  brew install surfer
  ```

## Optional: 6809 C Compilers

The `c_code/` builds use vbcc or gcc6809. They are not needed for
simulation and are not covered here yet.

## Known Issues

These are being fixed. Until then, some commands fail on a stock Mac.

- macOS ships bash 3.2. `sim/run_iv_dv.sh` and `sim/run_iv_fpga.sh` use a
  few bash 4 features and GNU-only options (`realpath -m`, `date +%N`).
- `asm/go_asm.sh` uses GNU `sed -i`.
- The helper tools in `asm/` (`s192hex`, `verihead`, `ihex_size`) and
  `urtl_asm_src/urtl_asm` are checked in as Linux programs. They are only
  needed to rebuild the assembly images and microcode, not to simulate.

## Troubleshooting

- **`brew install` can't download anything:** run
  `brew config` and `env | grep HOMEBREW`. A `HOMEBREW_*` setting may
  point Homebrew at a mirror you can't reach from your network.
- **`iverilog` is the wrong version:** run `which -a iverilog`. An older
  copy earlier in your `PATH` wins.
