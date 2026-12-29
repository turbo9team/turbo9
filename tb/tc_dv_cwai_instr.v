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
// Description: Testcase: CWAI with random IRQ/FIRQ/NMI wake
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 12.29.2026 - Kevin Phillipson
//   File created
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                      CWAI Testcase (random wake)
/////////////////////////////////////////////////////////////////////////////
// CWAI #imm with a random CC (I/F included) and imm. The agent sets random
// lines at the CWAI boundary, the only time they can change before the wake.
// If nothing would be unmasked after CC &= imm, NMI is forced so it wakes.
// The handler frame on U shows the wake (B = vector, CC = E/I/F).
//
//   code_under_test:
//     cwai  #imm
//     jmp   done_s_ptr

  `define TEST_CWAI_RESET_CYCLES   40  // (16  nominal)
  `define TEST_CWAI_START_CYCLES   200 // (100 nominal)
  `define TEST_CWAI_FINISH_CYCLES  500 // (100 nominal)

  ////////////////////////////////////////////////////////////////////////////
  // Test CWAI
  ////////////////////////////////////////////////////////////////////////////
  task tc_dv_cwai_instr;

    reg [15:0] addr_ptr;
    reg [31:0] rand32;

    reg [ 7:0] init_cc;
    reg [ 7:0] imm;
    reg [ 7:0] cc_wait; // CC while waiting (init_cc & imm)
    reg        irq;
    reg        firq;
    reg        nmi;

    integer error_cnt;
    integer rand_itr_idx;


  begin
    $display("[TB: tc_dv_cwai_instr]");
    $display("[TB: tc_dv_cwai_instr]");
    $display("[TB: tc_dv_cwai_instr] ////////////////////////////////////////////////////////////////////");
    $write("[TB; tc_dv_cwai_instr] // Testcase ");
    print_opcode_info(8'h00, 8'h3C, 1'b1);
    $display("[TB: tc_dv_cwai_instr] ////////////////////////////////////////////////////////////////////");

    rand_itr_idx = 1;
    error_cnt = 0;
    while ((rand_itr_idx <= rand_itr_total) && (error_cnt == 0)) begin

      $display("[TB: tc_dv_cwai_instr]");
      $write("[TB: tc_dv_cwai_instr] Random Iteration %0d of %0d for ", rand_itr_idx, rand_itr_total);
      print_opcode_info(8'h00, 8'h3C, 1'b1);


      ///////////////// Loading testbench template
      //
      if (rand_itr_idx == 1) begin
        $display("[TB: tc_dv_cwai_instr] Loading testbench template: %0s", hex_file);
        $readmemh(hex_file,`tb_mem);
      end else begin
        $display("[TB: tc_dv_cwai_instr] Skip loading testbench template for subsequent randomization iterations");
      end


      ///////////////// Randomizing data block
      //
      random_block_p(`asm_code_under_test,`asm_data_block_last_byte);
      $display("writing random data from `asm_code_under_test to `asm_data_block_last_byte");


      ///////////////// Pick CC, imm and the lines set at the CWAI boundary
      //
      rand32  = {$random(seed)}; // {} = unsigned
      init_cc = rand32[ 7:0];
      imm     = rand32[15:8];
      irq     = rand32[16];
      firq    = rand32[17];
      nmi     = rand32[18];
      cc_wait = init_cc & imm;
      if (~nmi & ~(firq & ~cc_wait[6]) & ~(irq & ~cc_wait[4])) begin
        nmi = 1'b1;
        $display("[TB: tc_dv_cwai_instr] nothing unmasked, forcing NMI");
      end
      $display("[TB: tc_dv_cwai_instr] CC=0x%2x imm=0x%2x (wait CC=0x%2x) IRQ=%b FIRQ=%b NMI=%b",
               init_cc, imm, cc_wait, irq, firq, nmi);


      ///////////////// Write opcode under test
      //
      addr_ptr = `asm_code_under_test;
      write_opcode(8'h00, 8'h3C, addr_ptr, 1'b0);
      write_tb_mem8p(addr_ptr++, imm); $display(" #$%2x", imm);
      $display(" *** OPCODE UNDER TEST *** ");


      ///////////////// Write JMP opcode & program done address
      //
      write_jump_done(1'b0, addr_ptr);


      ///////////////// Write random data to stack & vector table
      //
      random_block_p(`asm_stack_end, 16'hFFFF);
      $display("writing random data to stack & vector table *** This includes processor initalization state! ***");


      ///////////////// Initialize the processor state on the stack
      //
      write_tb_mem8p( `asm_init_cc,  init_cc);              $display("setting CC stack intialization value");
      write_tb_mem16p(`asm_init_u_s, `asm_data_block_end);  $display("setting U to `asm_data_block_end for the handler frames");
      write_tb_mem16p(`asm_init_pc,  `asm_code_under_test); $display("setting PC stack intialization value to `asm_code_under_test");


      ///////////////// Initialize Reset & Interrupt Vectors, load the agent
      //
      write_reset_vector(1'b0);
      write_interrupt_vectors(1'b0);
      irq_agent_set(1'b1, {irq, 1'b0}, {firq, 1'b0}, {nmi, 1'b0}); // bit 1 = CWAI boundary


      ///////////////// Copy testbench program into model and DUT memory
      //
      copy_tb_mem(rand_itr_idx == 1); // full copy once, RAMs start X


      ///////////////// Reset DUT and Model
      //
      $display("[TB: tc_dv_cwai_instr] Resetting DUT and Model");
      reset = 1'b1;
      wait_clk_cycles(4);


      ///////////////// Ensure the output port are cleared
      //
      $display("[TB: tc_dv_cwai_instr] Waiting for output ports of Model and DUT to clear...");
      wait_bits_clear(8'hFF, `TEST_CWAI_RESET_CYCLES, error_cnt);


      ///////////////// Release Reset and begin testcase
      //
      $display("[TB: tc_dv_cwai_instr] Release reset and begin testcase!");
      reset = 1'b0;


      ///////////////// Waiting for indication of begining of code under test
      //
      $display("[TB: tc_dv_cwai_instr] Waiting for Model and DUT to indicate begining of code under test...");
      wait_bits_set(8'h01, `TEST_CWAI_START_CYCLES, error_cnt);


      ///////////////// Waiting for indication of completed code under test
      //
      $display("[TB: tc_dv_cwai_instr] Waiting for Model and DUT to indicate completion of code under test...");
      wait_bits_set(8'h02, `TEST_CWAI_FINISH_CYCLES, error_cnt);

      wait_clk_cycles(4); // wait a few cycles to capture the output port in waveform dump

      error_cnt += `model_error; //add model error to error count


      $display("[TB: tc_dv_cwai_instr] Resetting DUT and Model");
      reset = 1'b1;
      wait_clk_cycles(4);

      ///////////////// Running a diff on the memories
      //
      $display("[TB: tc_dv_cwai_instr] Comparing DUT memory and Model memory...");
      error_cnt += mem_diff_cnt(1'b0, 1'b0);


      ///////////////// Test PASS / FAIL summary
      //
      if (error_cnt == 0) begin
        $write("[TB: tc_dv_cwai_instr] Test PASS for iteration %0d of %0d for ", rand_itr_idx, rand_itr_total);
        print_opcode_info(8'h00, 8'h3C, 1'b1);
        pass_test_cnt++;
      end else begin
        $display("[TB: tc_dv_cwai_instr] ERROR count: %0d", error_cnt);
        $write("[TB; tc_dv_cwai_instr] Test FAIL for iteration %0d of %0d for ", rand_itr_idx, rand_itr_total);
        print_opcode_info(8'h00, 8'h3C, 1'b1);
        save_tb_mem("tc_dv_cwai_instr", 8'h00, 8'h3C, rand_itr_idx);
        $display("[TB: tc_dv_cwai_instr] Exiting randomization iteration loop... ");
        fail_test_cnt++;
      end


      rand_itr_idx++;
    end

    irq_agent_set(1'b0, 32'h0, 32'h0, 32'h0); // leave the pins quiet for the next testcase
  end
  endtask

