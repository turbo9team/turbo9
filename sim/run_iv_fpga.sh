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
# Description: Run simulation script for Icarus Verilog, tb_fpga_top only.
#
# The simple one. Builds and runs the FPGA stim bench: a board top plus a UART
# agent, booting from the on-chip ROM and optionally uploading an S19 image.
# If you are new to this design, start here, then graduate to run_iv_dv.sh
# for real verification.
#
# ////////////////////////////////////////////////////////////////////////////
# History:
# 11.28.2026 - Kevin Phillipson
#   Created, replacing the csh run_iv.sh stim path
#
# ////////////////////////////////////////////////////////////////////////////
# [TURBO9_HEADER_END]

set -u

########################################## Locate ourselves
#
# Must be invoked from a directory parallel to 'tb', 'rtl' and 'asm'
# (e.g. sim/) -- everything below is relative to that directory.
INVOKED_FROM="$(pwd)"

if [[ ! -d ../tb || ! -d ../rtl || ! -d ../asm ]]; then
  echo "Can't find '../tb', '../rtl' or '../asm' relative to ${INVOKED_FROM}."
  echo "This script expects to be run from a directory parallel to them."
  exit 1
fi

TB=tb_fpga_top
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

########################################## Defaults
#
DUMP=0
BOARD="arty_a7"
DUT="turbo9_s"
RUN_NAME=""
SLOW_UART=0
S19_FILE="../asm/hello_world.s19"

########################################## Usage
#
usage() {
  cat <<USAGE

Usage:
  ${NAME} [options]

Examples:
  ${NAME}                              Boot and upload hello_world.s19
  ${NAME} --dump                       Same, plus a VCD waveform
  ${NAME} --s19=../asm/byte_sieve_6809.s19
  ${NAME} --dut=turbo9_gtr --name=gtr  Same on the Turbo9GTR SoC
  ${NAME} --board=basys_3              Same on the Basys 3 top level

Options:
  --board=NAME       Board top level: arty_a7 or basys_3 (default: ${BOARD})
  --dut=NAME         SoC variant: turbo9, turbo9_s, turbo9_r, turbo9_gt,
                     turbo9_gts or turbo9_gtr (default: ${DUT}). Sets
                     TURBO9_FPGA_SOC_<NAME>, see turbo9_rtl_config.vh.
  --dump        -d   Dump ${TB}.vcd, the whole hierarchy (memory arrays
                     are not dumped). ~67 MB for hello_world.
  --s19=PATH    -s=  S19 image to upload over the UART
                     (default: ${S19_FILE})
  --slow-uart        Build without TURBO9_RTL_SIM_T6551_FAST, so the UART
                     runs at its real divided baud rate. Far more faithful
                     and roughly 100x slower per serial byte.
  --name=NAME   -n=  Tag the run directory: ${TB}.NAME (lets runs go in
                     parallel without clobbering each other)
  --help        -h   This message

Notes:
  The ROM always loads turbo9_boot*.hex; RAM starts unknown and is filled
  by the boot ROM and the S19 upload. This bench has no back-door loader.

USAGE
}

########################################## Parse arguments
#
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dump|-d)        DUMP=1 ;;
    --board=*)        BOARD="${1#*=}" ;;
    --dut=*)          DUT="${1#*=}" ;;
    --slow-uart)      SLOW_UART=1 ;;
    --s19=*|-s=*)     S19_FILE="${1#*=}" ;;
    --name=*|-n=*)    RUN_NAME="${1#*=}" ;;
    --help|-h)        usage; exit 0 ;;
    *)
      echo "${NAME}: unknown argument '$1'" >&2
      usage
      exit 1
      ;;
  esac
  shift
done

case "${BOARD}" in
  arty_a7|basys_3) ;;
  *)
    echo "${NAME}: unknown --board '${BOARD}'" >&2
    usage
    exit 1
    ;;
esac

case "${DUT}" in
  turbo9|turbo9_s|turbo9_r|turbo9_gt|turbo9_gts|turbo9_gtr) ;;
  *)
    echo "${NAME}: unknown --dut '${DUT}'" >&2
    usage
    exit 1
    ;;
esac

########################################## Resolve the S19 before we chdir
#
if [[ -z "${S19_FILE}" ]]; then
  echo "${NAME}: an S19 image is required (--s19=PATH)" >&2
  exit 1
fi

S19_ABS="$(abspath "${S19_FILE}")"
if [[ ! -f "${S19_ABS}" ]]; then
  echo "${NAME}: S19 file not found: ${S19_FILE}" >&2
  exit 1
fi

BOOT_HEX_ABS=()
for h in turbo9_boot turbo9_boot_16bit turbo9_boot_even turbo9_boot_odd; do
  BOOT_HEX_ABS+=("$(abspath "../rtl/${h}.hex")")
  if [[ ! -f "../rtl/${h}.hex" ]]; then
    echo "${NAME}: boot ROM image not found: ../rtl/${h}.hex" >&2
    exit 1
  fi
done

########################################## Compile
#
WORKDIR="${TB}"
[[ -n "${RUN_NAME}" ]] && WORKDIR="${WORKDIR}.${RUN_NAME}"
mkdir -p "${WORKDIR}"
cd "${WORKDIR}" || exit 1

DEFINE_FLAGS=("-DTURBO9_FPGA_SOC_$(echo "${DUT}" | tr a-z A-Z)")
DEFINE_FLAGS+=("-DTURBO9_TB_BOARD_$(echo "${BOARD}" | tr a-z A-Z)")
if [[ "${SLOW_UART}" -eq 0 ]]; then
  DEFINE_FLAGS+=("-DTURBO9_RTL_SIM_T6551_FAST")
fi

COM_CMD=(iverilog -Wall -Wno-timescale -g2001 -f "../${FLIST}")
[[ "${#DEFINE_FLAGS[@]}" -gt 0 ]] && COM_CMD+=("${DEFINE_FLAGS[@]}")
COM_CMD+=(-o "${TB}.vvp")

echo ""
echo "Compile command: ${COM_CMD[*]}"
if ! "${COM_CMD[@]}" > "${TB}.iv.com.log" 2>&1; then
  echo "${NAME}: Compile FAILED for ${TB}. See ${WORKDIR}/${TB}.iv.com.log"
  tail -20 "${TB}.iv.com.log"
  exit 1
fi
echo "${NAME}: Compile OK for ${TB}"

########################################## Stage the memory images
#
# syncrom.v's ROM load is unconditional by design, and
# $readmemh resolves relative to the simulator's CWD, so the boot images have to
# sit right here.
cp "${BOOT_HEX_ABS[@]}" .

cp "${S19_ABS}" .
RUN_PLUSARGS=("+s19_file=$(basename "${S19_ABS}")")
[[ "${DUMP}" -eq 1 ]] && RUN_PLUSARGS+=("+dump")

########################################## Run
#
RUN_CMD=("./${TB}.vvp")
[[ "${#RUN_PLUSARGS[@]}" -gt 0 ]] && RUN_CMD+=("${RUN_PLUSARGS[@]}")

echo ""
echo "Run command: ${RUN_CMD[*]}"
echo ""
"${RUN_CMD[@]}" 2>&1 | tee "${TB}.iv.run.log"
rc="${PIPESTATUS[0]}"

########################################## Report
#
echo ""
echo "Run directory : ${INVOKED_FROM}/${WORKDIR}"
echo "Run log       : ${INVOKED_FROM}/${WORKDIR}/${TB}.iv.run.log"
[[ "${DUMP}" -eq 1 ]] && echo "Waveform      : ${INVOKED_FROM}/${WORKDIR}/${TB}.vcd"

# The bench prints its own verdict; trust it over vvp's exit status, which is
# 0 even after a $finish from the watchdog.
if grep -q 'Bench FAIL!' "${TB}.iv.run.log"; then
  rc=1
fi

if [[ -s fpga_console.txt ]]; then
  echo "UART console  : ${INVOKED_FROM}/${WORKDIR}/fpga_console.txt"
  echo ""
  echo "---------------- UART console capture ----------------"
  cat fpga_console.txt
  echo "------------------------------------------------------"
else
  echo ""
  echo "${NAME}: WARNING the UART console capture is empty."
  echo "${NAME}: The SoC did not print anything. Check ${TB}.iv.run.log."
  rc=1
fi

echo ""
if [[ "${rc}" -eq 0 ]]; then
  echo "${NAME}: DONE"
else
  echo "${NAME}: FAILED (exit ${rc})"
fi
exit "${rc}"
