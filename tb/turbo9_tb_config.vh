// [TURBO9_HEADER_START]
//////////////////////////////////////////////////////////////////////////////
//                          Turbo9 Microprocessor IP
//////////////////////////////////////////////////////////////////////////////
// Website: www.turbo9.org
// Contact: team[at]turbo9[dot]org
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_LICENSE_START]
// BSD-1-Clause
//
// Copyright (c) 2020-2023
// Kevin Phillipson
// Michael Rywalt
// All rights reserved.
//
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions are met:
//
// 1. Redistributions of source code must retain the above copyright notice,
//    this list of conditions and the following disclaimer.
//
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
// AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
// IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
// ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDERS OR CONTRIBUTORS BE
// LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
// CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
// SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
// INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
// CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
// ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
// POSSIBILITY OF SUCH DAMAGE.
// [TURBO9_LICENSE_END]
//////////////////////////////////////////////////////////////////////////////
// Engineer: Kevin Phillipson
// Description: Turbo9 DV testbench configuration defaults. This header
// centralizes parameter defaults, DUT selection, and hierarchy aliases used by
// the tb_dv_top simulation hierarchy.
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 06.29.2026 - Kevin Phillipson
//   File header added
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

`ifndef TURBO9_TB_CONFIG_VH
`define TURBO9_TB_CONFIG_VH

///////////////////// DUT Variant Selection
//
// Select the SoC/CPU variant instantiated by tb_dv_top. The default remains
// Turbo9S to preserve existing testbench behavior. Override from the compile
// command with one of these TURBO9_TB_DUT_* defines.

`ifndef TURBO9_TB_DUT_TURBO9
`ifndef TURBO9_TB_DUT_TURBO9_S
`ifndef TURBO9_TB_DUT_TURBO9_R
`ifndef TURBO9_TB_DUT_TURBO9_GT
`ifndef TURBO9_TB_DUT_TURBO9_GTS
`ifndef TURBO9_TB_DUT_TURBO9_GTR
  `define TURBO9_TB_DUT_TURBO9_S
`endif
`endif
`endif
`endif
`endif
`endif

///////////////////// Testbench Parameter Defaults
//
// These values are fed into the DV top and SoC model as normal Verilog
// parameters. Keep them guarded so a compile command can override specific
// settings without editing the testbench source.

`ifndef TURBO9_TB_MEM_ADDR_WIDTH
  `define TURBO9_TB_MEM_ADDR_WIDTH 16
  `define TURBO9_TB_MEM_FIRST_ADDR 16'h0000
  `define TURBO9_TB_MEM_LAST_ADDR  16'hFFFF
`endif

// Every SoC carries a boot ROM alongside its RAM. 9 bits = 512 bytes, exactly
// the boot image (rtl/turbo9_boot*.hex).
`ifndef TURBO9_TB_ROM_ADDR_WIDTH
  `define TURBO9_TB_ROM_ADDR_WIDTH 9
`endif

`ifndef TURBO9_TB_SOC_WB_PIPELINE_REG
  `define TURBO9_TB_SOC_WB_PIPELINE_REG 0
`endif

`ifndef TURBO9_TB_CPU_WB_PIPELINE_REG
  `define TURBO9_TB_CPU_WB_PIPELINE_REG 0
`endif

`ifndef TURBO9_TB_CPU_QUEUE_SIZE
  `define TURBO9_TB_CPU_QUEUE_SIZE 6
`endif

///////////////////// Model Simulation Options
//
// These TB/model-only behavior switches are opt-in enable macros. Leave them
// undefined by default so command-line defines only enable extra behavior.

// `define TURBO9_TB_MODEL_FAST       // Run behavioral 6809 model w/ no idle cycles
// `define TURBO9_TB_MODEL_VERBOSE    // Verbose 6809 model
// `define TURBO9_TB_MODEL_BREAK_DEC  // Intentionally break 6809 model DEC instruction

///////////////////// Testbench Hierarchy Aliases
//
// These aliases keep the included DV library code independent from the DUT
// variant selected below. They are intentionally TB-only hierarchical paths.

`define model_mem           I_tb_dv_soc_top_model.I_syncram.ram
`define model_rom_enable    I_tb_dv_soc_top_model.rom_enable_reg
`define model_cycle_cnt     I_tb_dv_soc_top_model.clk_cnt_rd_dat
`define model_clk_cnt_ctrl  I_tb_dv_soc_top_model.clk_cnt_ctrl_dat
`define model_error         I_tb_dv_soc_top_model.I_tb_dv_6809_model.model_error
`define model_uart_clk      I_tb_dv_soc_top_model.I_t6551.CLK_I
`define model_uart_rst      I_tb_dv_soc_top_model.I_t6551.RST_I
`define model_uart_rx_full  I_tb_dv_soc_top_model.I_t6551.rx_data_reg_full

`ifdef TURBO9_TB_DUT_TURBO9_GT
  `define dut_mem           I_soc_top_gt.I_syncram_dp.ram
  `define dut_rom_enable    I_soc_top_gt.rom_enable_reg
  `define dut_cycle_cnt     I_soc_top_gt.clk_cnt_rd_dat
  `define dut_clk_cnt_ctrl  I_soc_top_gt.clk_cnt_ctrl_dat
  `define dut_uart_clk      I_soc_top_gt.I_t6551.CLK_I
  `define dut_uart_rst      I_soc_top_gt.I_t6551.RST_I
  `define dut_uart_rx_full  I_soc_top_gt.I_t6551.rx_data_reg_full
  `define dut_core          I_soc_top_gt.I_turbo9_gt
`elsif TURBO9_TB_DUT_TURBO9_GTS
  `define TURBO9_16BIT_ALIGNED
  `define dut_mem_word      I_soc_top_gts.I_syncram_dp.ram
  `define dut_rom_enable    I_soc_top_gts.rom_enable_reg
  `define dut_cycle_cnt     I_soc_top_gts.clk_cnt_rd_dat
  `define dut_clk_cnt_ctrl  I_soc_top_gts.clk_cnt_ctrl_dat
  `define dut_uart_clk      I_soc_top_gts.I_t6551.CLK_I
  `define dut_uart_rst      I_soc_top_gts.I_t6551.RST_I
  `define dut_uart_rx_full  I_soc_top_gts.I_t6551.rx_data_reg_full
  `define dut_core          I_soc_top_gts.I_turbo9_gts
`elsif TURBO9_TB_DUT_TURBO9_GTR
  `define TURBO9_16BIT_UNALIGNED
  `define dut_mem_even      I_soc_top_gtr.I_even_syncram_dp.ram
  `define dut_mem_odd       I_soc_top_gtr.I_odd_syncram_dp.ram
  `define dut_rom_enable    I_soc_top_gtr.rom_enable_reg
  `define dut_cycle_cnt     I_soc_top_gtr.clk_cnt_rd_dat
  `define dut_clk_cnt_ctrl  I_soc_top_gtr.clk_cnt_ctrl_dat
  `define dut_uart_clk      I_soc_top_gtr.I_t6551.CLK_I
  `define dut_uart_rst      I_soc_top_gtr.I_t6551.RST_I
  `define dut_uart_rx_full  I_soc_top_gtr.I_t6551.rx_data_reg_full
  `define dut_core          I_soc_top_gtr.I_turbo9_gtr
`elsif TURBO9_TB_DUT_TURBO9_R
  // Two 8-bit lanes, each with its own word address: even addresses live in
  // I_even_syncram, odd in I_odd_syncram, both indexed by addr[15:1].
  `define TURBO9_16BIT_UNALIGNED
  `define dut_mem_even      I_soc_top_r.I_even_syncram.ram
  `define dut_mem_odd       I_soc_top_r.I_odd_syncram.ram
  `define dut_rom_enable    I_soc_top_r.rom_enable_reg
  `define dut_cycle_cnt     I_soc_top_r.clk_cnt_rd_dat
  `define dut_clk_cnt_ctrl  I_soc_top_r.clk_cnt_ctrl_dat
  `define dut_uart_clk      I_soc_top_r.I_t6551.CLK_I
  `define dut_uart_rst      I_soc_top_r.I_t6551.RST_I
  `define dut_uart_rx_full  I_soc_top_r.I_t6551.rx_data_reg_full
  `define dut_core          I_soc_top_r.I_turbo9_r
`elsif TURBO9_TB_DUT_TURBO9
  `define dut_mem           I_soc_top.I_syncram.ram
  `define dut_rom_enable    I_soc_top.rom_enable_reg
  `define dut_cycle_cnt     I_soc_top.clk_cnt_rd_dat
  `define dut_clk_cnt_ctrl  I_soc_top.clk_cnt_ctrl_dat
  `define dut_uart_clk      I_soc_top.I_t6551.CLK_I
  `define dut_uart_rst      I_soc_top.I_t6551.RST_I
  `define dut_uart_rx_full  I_soc_top.I_t6551.rx_data_reg_full
  `define dut_core          I_soc_top.I_turbo9
`else // TURBO9_TB_DUT_TURBO9_S (default)
  `define TURBO9_16BIT_ALIGNED
  // soc_top_s holds a single RAM_BYTE_WIDTH=2 syncram, not the two 8-bit lane
  // arrays soc_top_r uses, so its back-door takes a word index
  // plus a byte-lane select. Even addresses are the high byte: syncram lane 1
  // is bits [15:8], and turbo9_wr_dat[15:8] is what feeds the even-address
  // peripherals. read_dut_mem8/write_dut_mem8 in tb_dv_lib.v slice it, keyed
  // off TURBO9_16BIT_ALIGNED: one wide word here, flat bytes for plain turbo9.
  `define dut_mem_word      I_soc_top_s.I_syncram.ram
  `define dut_rom_word      I_soc_top_s.I_syncrom.rom
  `define dut_rom_enable    I_soc_top_s.rom_enable_reg
  `define dut_cycle_cnt     I_soc_top_s.clk_cnt_rd_dat
  `define dut_clk_cnt_ctrl  I_soc_top_s.clk_cnt_ctrl_dat
  `define dut_uart_clk      I_soc_top_s.I_t6551.CLK_I
  `define dut_uart_rst      I_soc_top_s.I_t6551.RST_I
  `define dut_uart_rx_full  I_soc_top_s.I_t6551.rx_data_reg_full
  `define dut_core          I_soc_top_s.I_turbo9_s
`endif

`define tb_mem              I_tb_dv_memory.memory

// DUT core internals for the irq agent (same below every soc_top variant)
`define dut_useq            `dut_core.I_turbo9_pipeline.I_turbo9_decode_stage.I_turbo9_uop_generator.I_turbo9_microsequencer
`define dut_pc              `dut_core.I_turbo9_pipeline.I_turbo9_execute_stage.I_turbo9_register_array.pc_reg
`define model_cpu           I_tb_dv_soc_top_model.I_tb_dv_6809_model

`endif
