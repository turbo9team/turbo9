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
// ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDERS AND CONTRIBUTORS BE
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
// Description: Testcase: NMI arming (directed)
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 12.27.2026 - Kevin Phillipson
//   File created
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                      NMI Arming Testcase (directed)
/////////////////////////////////////////////////////////////////////////////
// Reset jumps straight into the snippet (no start code), so NMI starts
// disarmed and the LDS is the first S write. The agent drives fixed NMI
// patterns around it; the U handler frames and interrupt_count show what
// was taken.
//
//   code_under_test:
//     inc   >gpo_port             ; 0 start flag
//     nop                         ; 1 edge here: not armed, dropped
//     nop                         ; 2
//     lds   #init_stack_data      ; 3 first S write: arms NMI
//     puls  u,y,x,dp,b,a,cc       ; 4 random init state, U = data_block_end
//     nop                         ; 5 edge here: taken
//     nop                         ; 6
//     jmp   done_s_ptr            ; 7

  `define TEST_NMI_TOTAL_PAT      3
  `define TEST_NMI_RESET_CYCLES   40  // (16  nominal)
  `define TEST_NMI_START_CYCLES   200 // (20  nominal)
  `define TEST_NMI_FINISH_CYCLES  500 // (100 nominal)

  ////////////////////////////////////////////////////////////////////////////
  // Test NMI Arming
  ////////////////////////////////////////////////////////////////////////////
  task tc_dv_nmi_instr;

    reg [15:0] addr_ptr;
    reg [31:0] rand32;

    reg [31:0] nmi_pat_list [0:`TEST_NMI_TOTAL_PAT-1];
    integer pat_idx;
    integer error_cnt;

    integer rand_itr_idx;


  begin
    // nmi_pat_list: bit i = NMI line at snippet boundary i (IRQ/FIRQ stay 0).
    // No edge on the LDS boundary itself, arm and edge would race.
    nmi_pat_list[0] = 'h02; // edge at 1 only                 : no NMI
    nmi_pat_list[1] = 'h22; // edge at 1, low at 2, edge at 5 : one NMI
    nmi_pat_list[2] = 'h7E; // high from 1 through 6          : no NMI


    for (pat_idx = 0; pat_idx < `TEST_NMI_TOTAL_PAT; pat_idx++) begin

      $display("[TB: tc_dv_nmi_instr]");
      $display("[TB: tc_dv_nmi_instr]");
      $display("[TB: tc_dv_nmi_instr] ////////////////////////////////////////////////////////////////////");
      $display("[TB: tc_dv_nmi_instr] // Testcase NMI pattern 0x%2x", nmi_pat_list[pat_idx][7:0]);
      $display("[TB: tc_dv_nmi_instr] ////////////////////////////////////////////////////////////////////");

      rand_itr_idx = 1;
      error_cnt = 0;
      while ((rand_itr_idx <= rand_itr_total) && (error_cnt == 0)) begin

        $display("[TB: tc_dv_nmi_instr]");
        $display("[TB: tc_dv_nmi_instr] Random Iteration %0d of %0d for NMI pattern 0x%2x", rand_itr_idx, rand_itr_total, nmi_pat_list[pat_idx][7:0]);


        ///////////////// Loading testbench template
        //
        if ((pat_idx == 0) && (rand_itr_idx == 1)) begin
          $display("[TB: tc_dv_nmi_instr] Loading testbench template: %0s", hex_file);
          $readmemh(hex_file,`tb_mem);
        end else begin
          $display("[TB: tc_dv_nmi_instr] Skip loading testbench template for subsequent randomization iterations");
        end


        ///////////////// Randomizing data block
        //
        random_block_p(`asm_code_under_test,`asm_data_block_last_byte);
        $display("writing random data from `asm_code_under_test to `asm_data_block_last_byte");


        ///////////////// Write snippet under test
        //
        addr_ptr = `asm_code_under_test;
        write_opcode(8'h00, 8'h7C, addr_ptr, 1'b1);           // INC >gpo_port
        write_tb_mem16p(addr_ptr, `asm_gpo_port); addr_ptr += 2; $display("gpo_port");
        write_opcode(8'h00, 8'h12, addr_ptr, 1'b1);           // NOP
        write_opcode(8'h00, 8'h12, addr_ptr, 1'b1);           // NOP
        write_opcode(8'h10, 8'hCE, addr_ptr, 1'b1);           // LDS #
        write_tb_mem16p(addr_ptr, `asm_init_stack_data); addr_ptr += 2; $display("init_stack_data");
        write_opcode(8'h00, 8'h35, addr_ptr, 1'b1);           // PULS
        write_tb_mem8p(addr_ptr++, 8'h7F); $display("u,y,x,dp,b,a,cc");
        write_opcode(8'h00, 8'h12, addr_ptr, 1'b1);           // NOP
        write_opcode(8'h00, 8'h12, addr_ptr, 1'b1);           // NOP
        $display(" *** CODE UNDER TEST *** ");


        ///////////////// Write JMP opcode & program done address
        //
        write_jump_done(1'b0, addr_ptr);


        ///////////////// Write random data to stack & vector table
        //
        random_block_p(`asm_stack_end, 16'hFFFF);
        $display("writing random data to stack & vector table *** This includes processor initalization state! ***");


        ///////////////// Initialize the processor state on the stack (pulled by the snippet)
        //
        write_tb_mem16p(`asm_init_u_s, `asm_data_block_end); $display("setting U to `asm_data_block_end for the handler frames");


        ///////////////// Reset vector into the snippet, interrupt vectors, agent
        //
        write_tb_mem16p(`asm_reset_vector, `asm_code_under_test); $display("setting Reset Vector to `asm_code_under_test (no start code)");
        write_interrupt_vectors(1'b0);
        I_tb_dv_irq_agent.irq_agent_set(1'b1, 32'h0, 32'h0, nmi_pat_list[pat_idx]);


        ///////////////// Copy testbench program into model and DUT memory
        //
        copy_tb_mem((pat_idx == 0) && (rand_itr_idx == 1)); // full copy once, RAMs start X


        ///////////////// Reset DUT and Model
        //
        $display("[TB: tc_dv_nmi_instr] Resetting DUT and Model");
        reset = 1'b1;
        wait_clk_cycles(4);


        ///////////////// Ensure the output port are cleared
        //
        $display("[TB: tc_dv_nmi_instr] Waiting for output ports of Model and DUT to clear...");
        wait_bits_clear(8'hFF, `TEST_NMI_RESET_CYCLES, error_cnt);


        ///////////////// Release Reset and begin testcase
        //
        $display("[TB: tc_dv_nmi_instr] Release reset and begin testcase!");
        reset = 1'b0;


        ///////////////// Waiting for indication of begining of code under test
        //
        $display("[TB: tc_dv_nmi_instr] Waiting for Model and DUT to indicate begining of code under test...");
        wait_bits_set(8'h01, `TEST_NMI_START_CYCLES, error_cnt);


        ///////////////// Waiting for indication of completed code under test
        //
        $display("[TB: tc_dv_nmi_instr] Waiting for Model and DUT to indicate completion of code under test...");
        wait_bits_set(8'h02, `TEST_NMI_FINISH_CYCLES, error_cnt);

        wait_clk_cycles(4); // wait a few cycles to capture the output port in waveform dump

        error_cnt += `model_error; //add model error to error count


        $display("[TB: tc_dv_nmi_instr] Resetting DUT and Model");
        reset = 1'b1;
        wait_clk_cycles(4);

        ///////////////// Running a diff on the memories
        //
        $display("[TB: tc_dv_nmi_instr] Comparing DUT memory and Model memory...");
        error_cnt += mem_diff_cnt(1'b0, 1'b0);


        ///////////////// Test PASS / FAIL summary
        //
        if (error_cnt == 0) begin
          $display("[TB: tc_dv_nmi_instr] Test PASS for iteration %0d of %0d for NMI pattern 0x%2x", rand_itr_idx, rand_itr_total, nmi_pat_list[pat_idx][7:0]);
          pass_test_cnt++;
        end else begin
          $display("[TB: tc_dv_nmi_instr] ERROR count: %0d", error_cnt);
          $display("[TB; tc_dv_nmi_instr] Test FAIL for iteration %0d of %0d for NMI pattern 0x%2x", rand_itr_idx, rand_itr_total, nmi_pat_list[pat_idx][7:0]);
          save_tb_mem("tc_dv_nmi_instr", 8'h00, nmi_pat_list[pat_idx][7:0], rand_itr_idx); // opcode field = pattern
          $display("[TB: tc_dv_nmi_instr] Exiting randomization iteration loop... ");
          fail_test_cnt++;
        end


        rand_itr_idx++;
      end
    end

    I_tb_dv_irq_agent.irq_agent_set(1'b0, 32'h0, 32'h0, 32'h0); // leave the pins quiet for the next testcase
  end
  endtask

