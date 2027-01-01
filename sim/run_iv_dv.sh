#!/bin/bash
# [TURBO9_HEADER_START]
# ////////////////////////////////////////////////////////////////////////////
#                          Turbo9 Microprocessor IP
# ////////////////////////////////////////////////////////////////////////////
# Website: www.turbo9.org
# Contact: team[at]turbo9[dot]org
# ////////////////////////////////////////////////////////////////////////////
# [TURBO9_LICENSE_START]
# BSD-1-Clause
#
# Copyright (c) 2020-2023
# Kevin Phillipson
# Michael Rywalt
# All rights reserved.
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions are met:
#
# 1. Redistributions of source code must retain the above copyright notice,
#    this list of conditions and the following disclaimer.
#
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
# AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
# IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
# ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDERS AND CONTRIBUTORS BE
# LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
# CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
# SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
# INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
# CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
# ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
# POSSIBILITY OF SUCH DAMAGE.
# [TURBO9_LICENSE_END]
# ////////////////////////////////////////////////////////////////////////////
# Engineer: Kevin Phillipson
# Description: Run simulation script for Icarus Verilog, tb_dv_top only.
#
# ////////////////////////////////////////////////////////////////////////////
# History:
# 07.25.2026 - Kevin Phillipson
#   File header added
#
# ////////////////////////////////////////////////////////////////////////////
# [TURBO9_HEADER_END]

set -u

########################################## Locate ourselves
#
# Must be invoked from a directory parallel to 'tb' and 'asm' (e.g. sim/ or
# regress/) -- everything below is relative to that directory
INVOKED_FROM="$(pwd)"

if [[ ! -d ../tb || ! -d ../asm ]]; then
  echo "Can't find '../tb' or '../asm' relative to ${INVOKED_FROM}."
  echo "This script expects to be run from a directory parallel to 'tb' and 'asm'."
  exit 1
fi

TB=tb_dv_top
TB_SRC=../tb/${TB}.v
FLIST=../tb/f.list.${TB}
NAME=$0

########################################## Portable absolute path
#
# macOS realpath has no -m. The file itself doesn't have to exist.
abspath() {
  local dir
  dir="$(cd "$(dirname "$1")" > /dev/null 2>&1 && pwd -P)" || dir="$(dirname "$1")"
  echo "${dir}/$(basename "$1")"
}

########################################## Known macros / plusargs (documentation only)
#
# Hand-maintained: this list is short and changes rarely, and a maintained
# table documents defaults better than regex-scraping the `ifndef guards in
# tb/turbo9_tb_config.vh would. The test case lists below are NOT
# hand-maintained -- see all_test_cases(), regress_test_cases(), and
# debug_test_cases().
print_macro_table() {
  cat <<'EOF'
  DUT variant select (pick one, default TURBO9_TB_DUT_TURBO9_S):
    TURBO9_TB_DUT_TURBO9
    TURBO9_TB_DUT_TURBO9_S
    TURBO9_TB_DUT_TURBO9_R
    TURBO9_TB_DUT_TURBO9_GT
    TURBO9_TB_DUT_TURBO9_GTS
    TURBO9_TB_DUT_TURBO9_GTR

  Parameter defaults:
    TURBO9_TB_MEM_ADDR_WIDTH=16
    TURBO9_TB_SOC_WB_PIPELINE_REG=0
    TURBO9_TB_CPU_WB_PIPELINE_REG=0
    TURBO9_TB_CPU_QUEUE_SIZE=6

  Behavior switches (opt-in, no value):
    TURBO9_TB_MODEL_VERBOSE     Verbose 6809 model
    TURBO9_TB_MODEL_BREAK_DEC   Intentionally break 6809 model DEC instruction
    TURBO9_RTL_SYNC_RESET       Use synchronous reset
    TURBO9_RTL_MIN_RESET        Reset minimal registers
    TURBO9_RTL_USE_X            Assign X in don't-care logic for optimization
    TURBO9_RTL_SIM_DEBUG        Decode debug strings in decode table files

  Behavior switches (default ON; --undefine=MACRO or -u=MACRO to disable):
    TURBO9_TB_MODEL_FAST        Run behavioral 6809 model w/ no idle cycles
    TURBO9_RTL_SIM_T6551_FAST   Run the T6551 UART model as fast as possible
EOF
}

print_plusarg_table() {
  cat <<'EOF'
  seed=N          Random seed (default: seed generated from system clock)
  rand_itr=N      Random iterations per test (default: testbench picks 1)
  hex_file=PATH   HEX image to load (default: asm/tb_dv_asm.hex; unused by tc_dv_run_s19)
  s19_file=PATH   S19 image to load (default: asm/hello_world.s19 for tc_dv_run_s19; no default otherwise)
  watchdog=N      Per-iteration hang limit in sysclk cycles (default: 400000000)
  dump            Boolean: dump <test_case>.vcd
  full_mem_check  Boolean: copy/compare all 64K every iteration (slow; finds a stray write)
EOF
}

########################################## Auto-derived test case lists
#
# Scraped from the marker-delimited blocks in tb_dv_top.v's case(test_case)
# so these can never drift out of sync with the testbench the way a
# hand-maintained list can.
# all_test_cases() is just the union of the other two, so any test_case
# arm that isn't inside one of the two marker blocks is silently excluded
# from --help's "Test cases" listing until it's added to a block.
regress_test_cases() {
  sed -n '/\[TURBO9_REGRESS_TEST_CASES_START\]/,/\[TURBO9_REGRESS_TEST_CASES_END\]/p' "${TB_SRC}" \
    | grep -oE '"[A-Za-z0-9_]+"' | tr -d '"'
}

debug_test_cases() {
  sed -n '/\[TURBO9_DEBUG_TEST_CASES_START\]/,/\[TURBO9_DEBUG_TEST_CASES_END\]/p' "${TB_SRC}" \
    | grep -oE '"[A-Za-z0-9_]+"' | tr -d '"'
}

all_test_cases() {
  regress_test_cases
  debug_test_cases
}

########################################## Usage
#
usage() {
  cat <<EOF

Usage:
  ${NAME} --test=<name> [options]
  ${NAME} --regress [options]

Single Test Examples:
  ${NAME} --test=tc_dv_dir_instr
  ${NAME} --test=tc_dv_dir_instr --define=TURBO9_RTL_SIM_DEBUG --plusarg=dump
  ${NAME} --test=tc_dv_run_hex -p="hex_file=../asm/tb_dv_asm.hex dump"
  ${NAME} --test=tc_dv_run_s19 -u=TURBO9_TB_MODEL_FAST -p=s19_file=../asm/byte_sieve_6809.s19

Regression Examples:
  ${NAME} --regress -d=TURBO9_TB_DUT_TURBO9_GTR -p=rand_itr=100
  ${NAME} --regress -n=before_fix -p=rand_itr=100

Options:
  --test=NAME      -t=  Run one test case (see list below)
  --regress        -r   Run the curated regression list (see list below)
  --name=NAME      -n=  Tag the run directory: tb_dv_top.NAME[.regress-date-stamp]
  --define=MACRO   -d=  Compile-time -DMACRO[=VAL]. Quote for list.
  --undefine=MACRO -u=  Remove MACRO define (default-ON's above). Quote for list.
  --plusarg=NAME   -p=  Runtime +NAME[=VAL]. Quote for list.
  --help           -h   Show this help

Known runtime plusargs understood by tb_dv_top.v:
$(print_plusarg_table)

Known compile-time macros (see tb/turbo9_tb_config.vh & rtl/turbo9_rtl_config.vh):
$(print_macro_table)

Verification test cases (can be run individually or by --regress):
  $(regress_test_cases | tr '\n' ' ')

Debug test cases (excluded from --regress):
  $(debug_test_cases | tr '\n' ' ')
EOF
}

########################################## Parse arguments
#
TEST=""
REGRESS=0
RUN_NAME=""
# Default-on compile-time macros. These speed up / instrument every run and
# are disabled per-macro with --undefine=/-u= rather than requiring the user
# to opt back into a "normal" mode.
DEFAULT_DEFINES=(TURBO9_RTL_SIM_T6551_FAST TURBO9_TB_MODEL_FAST)
DEFINES=("${DEFAULT_DEFINES[@]}")
UNDEFINES=()
PLUSARGS=()

if [[ $# -eq 0 ]]; then
  usage
  exit 0
fi

while [[ $# -gt 0 ]]; do
  case "$1" in
    --test=*|-t=*)     TEST="${1#*=}" ;;
    --regress|-r)      REGRESS=1 ;;
    --name=*|-n=*)     RUN_NAME="${1#*=}" ;;
    --define=*|-d=*)
      IFS=' ' read -ra _split <<< "${1#*=}"
      DEFINES+=("${_split[@]}")
      ;;
    --undefine=*|-u=*)
      IFS=' ' read -ra _split <<< "${1#*=}"
      UNDEFINES+=("${_split[@]}")
      ;;
    --plusarg=*|-p=*)
      IFS=' ' read -ra _split <<< "${1#*=}"
      PLUSARGS+=("${_split[@]}")
      ;;
    -h|--help)         usage; exit 0 ;;
    *)
      echo "Unknown argument: $1" >&2
      usage
      exit 1
      ;;
  esac
  shift
done

# Drop any define (default-on or explicitly added) named by --undefine=/-u=.
if [[ "${#UNDEFINES[@]}" -gt 0 ]]; then
  _filtered_defines=()
  for d in "${DEFINES[@]}"; do
    _drop=0
    for u in "${UNDEFINES[@]}"; do
      [[ "${d}" == "${u}" ]] && _drop=1 && break
    done
    [[ "${_drop}" -eq 0 ]] && _filtered_defines+=("${d}")
  done
  # ${A[@]+...}: bash 3.2 (macOS) calls an empty array unbound under set -u
  DEFINES=(${_filtered_defines[@]+"${_filtered_defines[@]}"})
fi

if [[ -z "${TEST}" && "${REGRESS}" -eq 0 ]]; then
  echo "Must pass --test=<name> or --regress." >&2
  usage
  exit 1
fi

if [[ -n "${TEST}" && "${REGRESS}" -eq 1 ]]; then
  echo "Pass either --test=<name> or --regress, not both." >&2
  exit 1
fi

if [[ -n "${TEST}" ]]; then
  if ! all_test_cases | grep -qx "${TEST}"; then
    echo "Unknown test case: ${TEST}" >&2
    echo "" >&2
    echo "Valid test cases:" >&2
    echo "  $(all_test_cases | tr '\n' ' ')" >&2
    exit 1
  fi
  TESTS=("${TEST}")
else
  TESTS=($(regress_test_cases))
fi

########################################## Script-level defaults
#
# Everything else is pure passthrough (the testbench's own $value$plusargs
# defaults apply if omitted). Only seed and hex_file get a script-side
# default: seed because generating one is a script concern, not a Verilog
# concern; hex_file because nearly every tc_dv_*_instr test needs a base
# image loaded to have any code to execute.
HAVE_SEED=0
HAVE_HEX=0
HAVE_S19=0
for pa in ${PLUSARGS[@]+"${PLUSARGS[@]}"}; do
  [[ "${pa}" == seed=*     ]] && HAVE_SEED=1
  [[ "${pa}" == hex_file=* ]] && HAVE_HEX=1
  [[ "${pa}" == s19_file=* ]] && HAVE_S19=1
done

if [[ "${HAVE_SEED}" -eq 0 ]]; then
  SEED=$(( (RANDOM << 16 | RANDOM << 1 | RANDOM & 1) & 0x7fffffff ))
  PLUSARGS+=("seed=${SEED}")
else
  for pa in "${PLUSARGS[@]}"; do
    [[ "${pa}" == seed=* ]] && SEED="${pa#seed=}"
  done
fi

if [[ "${TEST}" == "tc_dv_run_s19" ]]; then
  [[ "${HAVE_S19}" -eq 0 ]] && PLUSARGS+=("s19_file=${INVOKED_FROM}/../asm/hello_world.s19")
elif [[ "${HAVE_HEX}" -eq 0 ]]; then
  PLUSARGS+=("hex_file=${INVOKED_FROM}/../asm/tb_dv_asm.hex")
fi

########################################## Compile tb_dv_top
#
CUR_DATE="$(date +"%m-%d-%y.%H-%M-%S")"
WORKDIR="${TB}"
[[ -n "${RUN_NAME}" ]] && WORKDIR="${WORKDIR}.${RUN_NAME}"
[[ "${REGRESS}" -eq 1 ]] && WORKDIR="${WORKDIR}.${CUR_DATE}"

mkdir -p "${WORKDIR}"
cd "${WORKDIR}"

DEFINE_FLAGS=()
for d in ${DEFINES[@]+"${DEFINES[@]}"}; do
  DEFINE_FLAGS+=("-D${d}")
done

echo ""
echo "Defines: ${DEFINES[*]:-none}"
echo "Compiling ${TB}..."
if ! iverilog -Wall -Wno-timescale -f "../${FLIST}" -g2001 ${DEFINE_FLAGS[@]+"${DEFINE_FLAGS[@]}"} -o "${TB}.vvp" > "${TB}.iv.com.log" 2>&1; then
  echo "${NAME}: Compile FAILED for ${TB}"
  for t in "${TESTS[@]}"; do
    mkdir -p "${t}"
    echo "${NAME}: Compile FAILED for ${TB}" > "${t}/${t}.iv.run.log"
  done
  exit 1
fi
echo "${NAME}: Compile OK for ${TB}"

########################################## Run tb_dv_top
#
echo ""
for t in "${TESTS[@]}"; do
  mkdir -p "${t}"
  (
    cd "${t}"

    # syncrom.v always loads its hex, so every run dir needs them all:
    # 16-bit for soc_top_s, even/odd for soc_top_r, 8-bit for soc_top and
    # the model SoC.
    for h in turbo9_boot_16bit turbo9_boot_even turbo9_boot_odd turbo9_boot; do
      cp "$(cd "${INVOKED_FROM}" && abspath "../rtl/${h}.hex")" .
    done

    RUN_PLUSARGS=("test_case=${t}")
    for pa in "${PLUSARGS[@]}"; do
      case "${pa}" in
        hex_file=*)
          image="$(cd "${INVOKED_FROM}" && abspath "${pa#hex_file=}")"
          cp "${image}" .
          RUN_PLUSARGS+=("hex_file=${image}")
          ;;
        s19_file=*)
          image="$(cd "${INVOKED_FROM}" && abspath "${pa#s19_file=}")"
          cp "${image}" .
          RUN_PLUSARGS+=("s19_file=${image}")
          ;;
        *)
          RUN_PLUSARGS+=("${pa}")
          ;;
      esac
    done

    CMD=("../${TB}.vvp")
    for pa in "${RUN_PLUSARGS[@]}"; do
      CMD+=("+${pa}")
    done

    echo "Run command: ${CMD[*]}"
    "${CMD[@]}" > "${t}.iv.run.raw.log" 2>&1
    rc=$?
    echo "${rc}" > "${t}.iv.run.rc"
    if [[ ${rc} -eq 0 ]]; then
      echo "${NAME}: Run OK for ${TB}.${t}"
    else
      echo "${NAME}: Run FAILED for ${TB}.${t} (exit code ${rc})"
    fi
  ) &
done

wait

########################################## Filter Run Output Logs
#
rm -f "${TB}.summary.iv.run.log"
for t in "${TESTS[@]}"; do
  (
    cd "${t}"
    touch "${t}.iv.run.raw.log"
    grep -v "warning: dumping array word" "${t}.iv.run.raw.log" > "${t}.iv.run.log"
    grep "\[TB;" "${t}.iv.run.log" >> "../${TB}.summary.iv.run.log"
    rm -f "${t}.iv.run.raw.log"
    # A vvp killed by a signal (e.g. a segfault in Icarus itself) loses its
    # buffered output, so name the signal instead of leaving a cut-off log.
    rc="$(cat "${t}.iv.run.rc" 2>/dev/null || echo 0)"
    rm -f "${t}.iv.run.rc"
    if [[ ${rc} -gt 128 ]]; then
      echo "[TB; run_iv_dv.sh   ] Test FAIL for ${t}: vvp exited with code ${rc} (SIG$(kill -l $((rc - 128)))), simulator crash (see ${t}/${t}.iv.run.log)" >> "../${TB}.summary.iv.run.log"
    # Require the bench's verdict: a vvp that never ran or died prints no
    # "[TB;" FAIL line and would otherwise pass.
    elif ! grep -q "Testbench PASS!" "${t}.iv.run.log"; then
      echo "[TB; run_iv_dv.sh   ] Test FAIL for ${t}: no \"Testbench PASS!\" (see ${t}/${t}.iv.run.log)" >> "../${TB}.summary.iv.run.log"
    fi
  )
done

########################################## Output PASS / FAIL Result
#
echo ""
echo "" >> "${TB}.summary.iv.run.log"
echo "${NAME}: Seed = ${SEED}"
echo "${NAME}: Seed = ${SEED}" >> "${TB}.summary.iv.run.log"

if grep -q FAIL "${TB}.summary.iv.run.log"; then
  echo "${NAME}: Run summary: FAIL for ${TB}"
  echo "${NAME}: Run summary: FAIL for ${TB}" >> "${TB}.summary.iv.run.log"
  touch "${TB}.summary.iv.run.FAIL"
  rm -f "${TB}.summary.iv.run.PASS"
  [[ "${REGRESS}" -eq 1 ]] && { cd ..; mv "${WORKDIR}" "${WORKDIR}.FAIL"; }
else
  echo "${NAME}: Run summary: PASS for ${TB}"
  echo "${NAME}: Run summary: PASS for ${TB}" >> "${TB}.summary.iv.run.log"
  touch "${TB}.summary.iv.run.PASS"
  rm -f "${TB}.summary.iv.run.FAIL"
  [[ "${REGRESS}" -eq 1 ]] && { cd ..; mv "${WORKDIR}" "${WORKDIR}.PASS"; }
fi

echo ""
