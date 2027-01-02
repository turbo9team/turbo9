# Turbo9 on macOS

How to set up a Mac to simulate the Turbo9, rebuild its assembly and
microcode, and build it for an FPGA. Simulation works on Apple Silicon and
Intel Macs. The FPGA tools need Apple Silicon.

## What You Need

| Tool | Version | Used for |
|------|---------|----------|
| Xcode Command Line Tools | any recent | `git`, `make`, `cc` |
| [Homebrew](https://brew.sh) | any recent | installing the rest |
| [Icarus Verilog](https://github.com/steveicarus/iverilog) | 13.0 (12.0 also works) | simulation |
| [LWTOOLS](http://www.lwtools.ca/) | 4.x | `lwasm`, the 6809 assembler |
| A waveform viewer | optional | viewing `.vcd` dumps |
| [apio](https://github.com/FPGAwars/apio) | 1.7.0, optional | building and loading FPGA bitstreams |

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

## Rebuild the Assembly and Microcode

Only needed if you change them. The helper tools build themselves from
source the first time:

```sh
cd asm && ./go_asm.sh hello_world
cd rtl/urtl && ./make_turbo9_urtl.sh
```

Each line starts from the top of the repo.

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

## Optional: FPGA Tools (apio)

apio wraps the open source FPGA tools (yosys, nextpnr and openFPGALoader)
and picks versions that work together. You don't need Vivado. Its Mac
installer is for Apple Silicon only.

1. Download the installer and check it:

   ```sh
   curl -LO https://github.com/FPGAwars/apio/releases/download/2026-12-18/apio-cli-darwin-arm64-20261218-installer.pkg
   shasum -a 256 apio-cli-darwin-arm64-20261218-installer.pkg
   # 9e809ed8a7e749c27799ce6f7436009fee917bdde6f5dca58b7e6c00f2574624
   ```

2. Install it for every user on the Mac. The package is unsigned, so if you
   downloaded it with a browser, run `xattr -c` on the file first:

   ```sh
   sudo installer -pkg apio-cli-darwin-arm64-20261218-installer.pkg -target /
   ```

   It goes in `/Applications/Apio`, and `/etc/paths.d/Apio` adds it to the
   `PATH`.

3. Open a new terminal and download the tools. Every user does this once.
   They take 3.5 GB in `~/.apio`:

   ```sh
   apio --version                 # Apio CLI version 1.7.0 ...
   apio packages install
   ```

4. Check that apio knows the boards:

   ```sh
   apio boards | grep -E "basys3|arty-a7"
   ```

To uninstall, delete `/Applications/Apio`, `/etc/paths.d/Apio` and `~/.apio`.

## Optional: 6809 C Compilers

The `c_code/` builds use vbcc or gcc6809. They are not needed for
simulation and are not covered here yet.

## Troubleshooting

- **`brew install` can't download anything:** run
  `brew config` and `env | grep HOMEBREW`. A `HOMEBREW_*` setting may
  point Homebrew at a mirror you can't reach from your network.
- **`iverilog` is the wrong version:** run `which -a iverilog`. An older
  copy earlier in your `PATH` wins.
