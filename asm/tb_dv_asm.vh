////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//      Definition file                                                       //
//                                                                            //
////////////////////////////////////////////////////////////////////////////////

`define asm_code_under_test                 16'hF856
`define asm_code_under_test_br_bwd          16'hFAED
`define asm_code_under_test_br_fwd          16'hFBEC
`define asm_code_under_test_idx_pc8_bwd     16'hFAEE
`define asm_code_under_test_idx_pc8_fwd     16'hFBED
`define asm_code_under_test_mid             16'hFB6B
`define asm_data_addr                       16'hFBED
`define asm_data_block_end                  16'hFE80
`define asm_data_block_last_byte            16'hFE7F
`define asm_done_s_ptr                      16'hF81B
`define asm_done_s_ptr_loop                 16'hF820
`define asm_done_u_ptr                      16'hF823
`define asm_done_u_ptr_loop                 16'hF828
`define asm_firq_vector                     16'hFFF6
`define asm_gpo_port                        16'hFF00
`define asm_image_start                     16'hF800
`define asm_init_a                          16'hFEF5
`define asm_init_b                          16'hFEF6
`define asm_init_cc                         16'hFEF4
`define asm_init_dp                         16'hFEF7
`define asm_init_pc                         16'hFEFE
`define asm_init_stack_data                 16'hFEF4
`define asm_init_u_s                        16'hFEFC
`define asm_init_x                          16'hFEF8
`define asm_init_y                          16'hFEFA
`define asm_interrupt_count                 16'hF855
`define asm_interrupt_handler_done          16'hF84B
`define asm_interrupt_handler_firq          16'hF837
`define asm_interrupt_handler_irq           16'hF841
`define asm_interrupt_handler_nmi           16'hF849
`define asm_interrupt_handler_reserved      16'hF82B
`define asm_interrupt_handler_rti_irq       16'hF83B
`define asm_interrupt_handler_swi           16'hF845
`define asm_interrupt_handler_swi2          16'hF833
`define asm_interrupt_handler_swi3          16'hF82F
`define asm_io_block                        16'hFF00
`define asm_irq_vector                      16'hFFF8
`define asm_nmi_vector                      16'hFFFC
`define asm_reserved_vector                 16'hFFF0
`define asm_reset_vector                    16'hFFFE
`define asm_rti_cnt_ctrl                    16'hFF08
`define asm_stack_end                       16'hFE80
`define asm_start_s_ptr                     16'hF800
`define asm_start_u_ptr                     16'hF80E
`define asm_swi2_vector                     16'hFFF4
`define asm_swi3_vector                     16'hFFF2
`define asm_swi_vector                      16'hFFFA
`define asm_vector_table                    16'hFFF0
