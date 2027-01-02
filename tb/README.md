



# Testbench & Testcases
|                         |                                                              |
|-------------------------|--------------------------------------------------------------|
| README.md               |   This file                                                  |
| f.list.tb_dv_top        |   File list for the DV testbench                             |
| f.list.tb_fpga_top      |   File list for the FPGA stim bench                          |
| tb_dv_6809_model.v      |   Testbench: 6809 behavioral model                           |
| tb_dv_asm.vh            |   Defines from tb_dv_asm.asm                                 |
| tb_dv_irq_agent.v       |   Testbench: Interrupt agent (random IRQ/FIRQ/NMI)           |
| tb_dv_lib.v             |   Testbench: Library of functions and tasks                  |
| tb_dv_memory.v          |   Testbench: wrapper for memory array                        |
| tb_dv_soc_top_model.v   |   Testbench: SoC wrapper around the 6809 model               |
| tb_dv_top.v             |   Testbench: Top level of the DV testbench                   |
| tb_dv_uart_agent.v      |   Testbench: UART agent (console capture, S19 upload)        |
| tb_fpga_top.v           |   Stimbench: Top level, a board top plus a UART agent        |
| tc_dv_cwai_sync_instr.v |   Testcase: CWAI & SYNC waits                                |
| tc_dv_dir_instr.v       |   Testcase: Direct instructions                              |
| tc_dv_exg_tfr_instr.v   |   Testcase: Exchange & transfer instructions                 |
| tc_dv_ext_ind_instr.v   |   Testcase: Extended indirect                                |
| tc_dv_ext_instr.v       |   Testcase: Extended instructions                            |
| tc_dv_gpio.v            |   Testcase: GPI/GPO ports & SOC_CFG                          |
| tc_dv_idx_0b_instr.v    |   Testcase: Indexed no offset instructions                   |
| tc_dv_idx_16b_instr.v   |   Testcase: Indexed 16-bit offset instructions               |
| tc_dv_idx_5b_instr.v    |   Testcase: Indexed 5-bit offset instructions                |
| tc_dv_idx_8b_instr.v    |   Testcase: Indexed 8-bit offset instructions                |
| tc_dv_idx_a_instr.v     |   Testcase: Indexed A offset instructions                    |
| tc_dv_idx_b_instr.v     |   Testcase: Indexed B offset instructions                    |
| tc_dv_idx_d_instr.v     |   Testcase: Indexed D offset instructions                    |
| tc_dv_idx_m1_instr.v    |   Testcase: Indexed Minus 1 instructions                     |
| tc_dv_idx_m2_instr.v    |   Testcase: Indexed Minus 2 instructions                     |
| tc_dv_idx_p1_instr.v    |   Testcase: Indexed Plus 1 instructions                      |
| tc_dv_idx_p2_instr.v    |   Testcase: Indexed Plus 2 instructions                      |
| tc_dv_idx_pc16_instr.v  |   Testcase: Indexed PC 16-bit offset instructions            |
| tc_dv_idx_pc8_instr.v   |   Testcase: Indexed PC 8-bit offset instructions             |
| tc_dv_imm_instr.v       |   Testcase: Immediate instructions                           |
| tc_dv_ind_0b_instr.v    |   Testcase: Indirect no offset                               |
| tc_dv_ind_16b_instr.v   |   Testcase: Indirect 16-bit offset                           |
| tc_dv_ind_8b_instr.v    |   Testcase: Indirect 8-bit offset                            |
| tc_dv_ind_a_instr.v     |   Testcase: Indirect A offset                                |
| tc_dv_ind_b_instr.v     |   Testcase: Indirect B offset                                |
| tc_dv_ind_d_instr.v     |   Testcase: Indirect D offset                                |
| tc_dv_ind_m2_instr.v    |   Testcase: Indirect Minus 2                                 |
| tc_dv_ind_p2_instr.v    |   Testcase: Indirect Plus 2                                  |
| tc_dv_ind_pc16_instr.v  |   Testcase: Indirect PC 16-bit offset                        |
| tc_dv_ind_pc8_instr.v   |   Testcase: Indirect PC 8-bit offset                         |
| tc_dv_inh_instr.v       |   Testcase: Inherent instructions                            |
| tc_dv_irq_rand.v        |   Testcase: Random IRQ/FIRQ/NMI                              |
| tc_dv_nmi.v             |   Testcase: NMI arming                                       |
| tc_dv_rel16_instr.v     |   Testcase: Relative 16-bit instructions                     |
| tc_dv_rel_instr.v       |   Testcase: Relative 8-bit instructions                      |
| tc_dv_rti_counter.v     |   Testcase: RTI counter                                      |
| tc_dv_run_hex.v         |   Testcase: Run a HEX image                                  |
| tc_dv_run_s19.v         |   Testcase: Run an S19 image via the boot monitor            |
| tc_dv_sau_instr.v       |   Testcase: Sequential Arithmetic Unit instructions          |
| tc_dv_swi_instr.v       |   Testcase: Software interrupts                              |
| turbo9_boot.vh          |   Defines from the boot ROM assembly                         |
| turbo9_tb_config.vh     |   Testbench config: DUT variant select and TB aliases        |
|                         |                                                              |
