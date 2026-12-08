# Repository Guidelines

## Project Structure & Module Organization

Turbo9 is a Verilog 2001 CPU/IP project for a pipelined 6809-compatible processor. Core RTL lives in `rtl/`; top-level variants are `turbo9.v`, `turbo9_s.v`, `turbo9_r.v`, `turbo9_gt.v`, `turbo9_gts.v`, `turbo9_gtr.v`, and matching `soc_top*.v` wrappers. uRTL source is in `rtl/urtl/`, while the C implementation of the uRTL assembler is in `urtl_asm_src/`. Verification code and file lists are in `tb/`; simulation launch scripts and GTKWave setup files are in `sim/`. Assembly programs and generated HEX/S19 images are in `asm/`. C benchmarks, libraries, and cross-compiler build directories are under `c_code/`. FPGA bitstreams are stored in `fpga/bit_files/`.

## Build, Test, and Development Commands

- `cd sim && ./run_iv_fpga.sh` builds and runs the FPGA stim bench (`tb_fpga_top`): boots `fpga_top` from its ROM, captures the UART console and uploads an S19. This is the simplest thing to run and the best starting point on an unfamiliar checkout. `--dut=turbo9_gt` etc. picks the SoC variant (`TURBO9_FPGA_SOC_*` in `rtl/turbo9_rtl_config.vh`, default `turbo9_s`); `--help` lists the rest.
- `cd sim && ./run_iv_dv.sh --test=tc_dv_dir_instr` compiles and runs one Icarus Verilog DV testcase. `--help` lists the test cases, defines and plusargs.
- `cd sim && ./run_iv_dv.sh --regress -p=rand_itr=5` runs the curated regression list with five randomized iterations per test. Add `-d=TURBO9_TB_DUT_TURBO9_R` etc. to pick a DUT variant.
- Verification after a change, in tiers:
  - Default, every change (~2 s): `cd sim && ./run_iv_dv.sh --test=tc_dv_dir_instr` (turbo9_s).
  - Touched a testcase: also run it with `--test=<that test>`. The fast regression skips the debug block (`tc_dv_run_hex`, `tc_dv_run_s19`).
  - Touched `fpga_top`, the boot ROM, the UART or the S19 upload path: also `cd sim && ./run_iv_fpga.sh`.
  - Touched RTL or uRTL: `cd regress && ./run_regress_fast.sh` (~20 s per variant), once, before the commit.
  - On request only: `cd regress && ./run_regress.sh` (10 iterations per test).
- DV iterations copy/compare only `asm_image_start` and up; one full 64K compare runs at the end of each test. If that final compare fails, rerun with `-p=full_mem_check` to find the iteration that made the stray write.
- `cd urtl_asm_src && make all` rebuilds the uRTL assembler. `cd rtl/urtl && ./make_turbo9_urtl.sh` regenerates `rtl/turbo9_urtl_*.v` from it.
- `cd c_code/build_vbcc && make` or `cd c_code/build_gcc && make` builds sample C programs to `.s19`, assuming the relevant 6809 toolchain is installed.

## Coding Style & Naming Conventions

- Match the existing style, architecture, and conventions of the surrounding file.
- Prefer simple, maintainable solutions over clever ones. Leave the code cleaner than you found it.
- Indent 2 spaces. Don't use actual tab characters unless required.
- Use only characters that exist on a standard keyboard, meaning printable ASCII. No em dashes, en dashes, curly quotes, or non-breaking spaces, in comments, headers, commit messages, PR descriptions or docs.

### Comments

- New source files keep the existing BSD-1-Clause file header.
- Use banner-style section comments to divide a file into its logical blocks (module I/O, internal signals, logic, sub-sections within logic). This is the primary way code gets organized, not prose.
- Write prose comments only where there's a real design decision, non-obvious assumption, tradeoff, or gotcha, not on routine blocks. Explain intent, never restate the code. A one-line label or no comment at all is correct when the code is self-explanatory.
- Hold a prose block to 2-3 lines; past that needs a real reason. Short one-liners are always fine: a terse label between lines, or a brief end-of-line note.
- Update comments when modifying existing code.
- Never mention an AI coding agent, assistant, or tool in a code comment, commit message, or PR description.

### Verilog

- Keep RTL compatible with Verilog 2001 and Icarus Verilog, readable and synthesis-friendly.
- Explicit `wire` declarations, uppercase port suffixes such as `CLK_I`, `RST_I`, `DAT_O`, and module/file names matching the hardware block.
- Keep combinational and sequential logic clearly separated. Meaningful signal names, explicit reset behavior.
- Consider timing, area, power, and verification impact when proposing architectural changes.
- Column-align declarations, port maps, and trailing comments within each local block. Keep `parameter` and `localparam` compact as `name = value`.
- Preserve existing alignment when editing nearby lines. If a new name is longer than the block's column width, re-pad the whole block.

### Naming

- Testcases are `tc_dv_*_instr.v`. Testbenches are `tb_dv_*` or `tb_fpga_*` (the old `tb_stim_*` bench was replaced by `tb/tb_fpga_top.v`).
- C is plain C with small file-local helpers, headers paired as `name.c`/`name.h`.

There is exactly one reset-sync macro in this project. Don't introduce additional per-module or per-tier reset macros. All RTL (both CPU-core and SoC/peripheral, files that `` `include "turbo9_rtl_config.vh"``) guards each clocked always-block with `` `ifdef TURBO9_RTL_SYNC_RESET`` / `` `else`` / `` `endif``, following the pattern in `rtl/turbo9_register_array.v` or `rtl/clk_div.v`. `rtl/turbo9_cpu_config.vh`/`rtl/turbo9_soc_config.vh` no longer exist; both were merged into `turbo9_rtl_config.vh`.

## Testing Guidelines

Use Icarus Verilog for normal verification. Add new instruction-level tests as `tb/tc_dv_<feature>_instr.v`, include them from the appropriate `tb/f.list.*`, and add a `case (test_case)` arm for them in `tb/tb_dv_top.v`. Check `sim/<tb>/<test>/*.iv.run.log` (regression runs land in `regress/tb_*/`) and the generated summary log; a passing run creates `tb_dv_top.summary.iv.run.PASS`.

`run_iv_dv.sh` does not keep a hand-maintained test list. It scrapes the names out of the marker-delimited blocks in `tb/tb_dv_top.v` (`[TURBO9_REGRESS_TEST_CASES_START]` / `[TURBO9_DEBUG_TEST_CASES_START]`) and rejects a `--test=` name that is not in them, so a typo now errors instead of silently running a vacuous 0-pass/0-fail test.

The trap that remains is the other direction: a `case (test_case)` arm placed outside both marker blocks is silently excluded from the regression and from `--help`, so it simply never runs. When you add a testcase, put its arm inside the regression block (or the debug block if it is not regression-worthy), not merely somewhere in the `case`.

Primary supported variants are `turbo9` and `turbo9_s`; `run_regress_fast.sh` covers those two. `turbo9_r`, `turbo9_gt`, `turbo9_gts` and `turbo9_gtr` also pass DV. When a change touches a bus wrapper, a `soc_top*` or the shared memory models, also run the affected variant with `-d=TURBO9_TB_DUT_<VARIANT>`, or `run_regress.sh` for all six.

## Commit & Pull Request Guidelines

Recent commit subjects are short, imperative or descriptive phrases, for example `clean up asm files` and `Add TODO list`. Keep commits focused by subsystem. Pull requests should state the RTL, testbench, uRTL, C, or assembly area changed; list commands run; mention required external tools; and include waveform screenshots only when debugging or visual behavior is relevant.

## Security & Configuration Tips

Do not commit local toolchain paths, generated simulator run directories, or temporary waveform files unless they are intentional reference artifacts. Keep checked-in HEX/S19 images synchronized with their source assembly or C programs when changing boot or testcase code. Never mention AI coding agents (See Comments)
