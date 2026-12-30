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
# Description: Command to run regressions
#
# ////////////////////////////////////////////////////////////////////////////
# History:
# 07.14.2023 - Kevin Phillipson
#   File header added
#
# ////////////////////////////////////////////////////////////////////////////
# [TURBO9_HEADER_END]

# All variants.
../sim/run_iv_dv.sh --regress --plusarg=rand_itr=10 --define=TURBO9_TB_DUT_TURBO9     --name=dut_turbo9
../sim/run_iv_dv.sh --regress --plusarg=rand_itr=10 --define=TURBO9_TB_DUT_TURBO9_S   --name=dut_turbo9_s
../sim/run_iv_dv.sh --regress --plusarg=rand_itr=10 --define=TURBO9_TB_DUT_TURBO9     --define=TURBO9_RTL_MIN_RESET --name=dut_turbo9_min_reset
../sim/run_iv_dv.sh --regress --plusarg=rand_itr=10 --define=TURBO9_TB_DUT_TURBO9_S   --define=TURBO9_RTL_MIN_RESET --name=dut_turbo9_s_min_reset
../sim/run_iv_dv.sh --regress --plusarg=rand_itr=10 --define=TURBO9_TB_DUT_TURBO9_R   --name=dut_turbo9_r
../sim/run_iv_dv.sh --regress --plusarg=rand_itr=10 --define=TURBO9_TB_DUT_TURBO9_GT  --name=dut_turbo9_gt
../sim/run_iv_dv.sh --regress --plusarg=rand_itr=10 --define=TURBO9_TB_DUT_TURBO9_GTS --name=dut_turbo9_gts
../sim/run_iv_dv.sh --regress --plusarg=rand_itr=10 --define=TURBO9_TB_DUT_TURBO9_GTR --name=dut_turbo9_gtr

