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
// Description: Testcase: Software interrupt instructions (SWI/SWI2/SWI3)
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 12.27.2026 - Kevin Phillipson
//   File created
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//               Software Interrupt Instruction Testcase
/////////////////////////////////////////////////////////////////////////////
// Code under test is one SWI/SWI2/SWI3. The tb_dv_asm handler tags the frame
// (B, X, A = count), pushes everything on U, bumps interrupt_count and RTIs
// back into the JMP to done, so the round trip is in the memory compare.

  `define TEST_SWI_TOTAL_INSTR    3
  `define TEST_SWI_RESET_CYCLES   40  // (16  nominal)
  `define TEST_SWI_START_CYCLES   200 // (100 nominal)
  `define TEST_SWI_FINISH_CYCLES  500 // (240 nominal)

  ////////////////////////////////////////////////////////////////////////////
  // Test Software Interrupt Instructions
  ////////////////////////////////////////////////////////////////////////////
  task tc_dv_swi_instr;

    reg [15:0] addr_ptr;
    reg [15:0] stack_ptr;
    reg [31:0] rand32;

    integer swi_instr_list [0:`TEST_SWI_TOTAL_INSTR-1];
    integer instr_idx;
    integer error_cnt;

    integer rand_itr_idx;

    reg        stack_ptr_sel;
    reg [ 7:0] prebyte;
    reg [ 7:0] opcode;


  begin
    // swi_instr_list define:
    // [23:20] : Stack ptr sel : 'h0 = S     / 'h1 = U      / 'h2 = random
    // [19:16] : Operand size  : unused
    // [15: 8] : Prebyte       : 'h00 = none / 'h10 = Page2 / 'h11 = Page3
    // [ 7: 0] : Opcode

    swi_instr_list[0] =  'h00_2_0_00_3F; // SWI
    swi_instr_list[1] =  'h00_2_0_10_3F; // SWI2
    swi_instr_list[2] =  'h00_2_0_11_3F; // SWI3


    for (instr_idx = 0; instr_idx < `TEST_SWI_TOTAL_INSTR; instr_idx++) begin

      ///////////////// Load the instruction setup
      //
      opcode        = swi_instr_list[instr_idx][ 7: 0];
      prebyte       = swi_instr_list[instr_idx][15: 8];
      $display("[TB: tc_dv_swi_instr]");
      $display("[TB: tc_dv_swi_instr]");
      $display("[TB: tc_dv_swi_instr] ////////////////////////////////////////////////////////////////////");
      $write("[TB; tc_dv_swi_instr] // Testcase ");
      print_opcode_info(prebyte, opcode, 1'b1);
      $display("[TB: tc_dv_swi_instr] ////////////////////////////////////////////////////////////////////");

      rand_itr_idx = 1;
      error_cnt = 0;
      while ((rand_itr_idx <= rand_itr_total) && (error_cnt == 0)) begin

        $display("[TB: tc_dv_swi_instr]");
        $write("[TB: tc_dv_swi_instr] Random Iteration %0d of %0d for ",rand_itr_idx,rand_itr_total);
        print_opcode_info(prebyte, opcode, 1'b1);

        ///////////////// Select or randomize the stack pointer
        //
        stack_ptr_sel = choose_stack_ptr(swi_instr_list[instr_idx][21:20]);


        ///////////////// Loading testbench template
        //
        if (rand_itr_idx == 1) begin
          $display("[TB: tc_dv_swi_instr] Loading testbench template: %0s", hex_file);
          $readmemh(hex_file,`tb_mem);
        end else begin
          $display("[TB: tc_dv_swi_instr] Skip loading testbench template for subsequent randomization iterations");
        end


        ///////////////// Randomizing data block
        //
        random_block_p(`asm_code_under_test,`asm_data_block_last_byte);
        $display("writing random data from `asm_code_under_test to `asm_data_block_last_byte");


        ///////////////// Write opcode under test
        //
        //           code_under_test:
        // 10 3F       swi2
        // 7E F8 1B    jmp   done_s_ptr
        //
        addr_ptr = `asm_code_under_test;
        write_opcode(prebyte, opcode, addr_ptr, 1'b0);
        $display(" *** OPCODE UNDER TEST *** ");


        ///////////////// Write JMP opcode & program done address
        //
        write_jump_done(stack_ptr_sel, addr_ptr);


        ///////////////// Write random data to stack & vector table
        //
        random_block_p(`asm_stack_end, 16'hFFFF);
        $display("writing random data to stack & vector table *** This includes processor initalization state! ***");


        ///////////////// Initialize the processor state on the stack
        //
        // The start code leaves the selected pointer at io_block. The other
        // one is pulled from init_u_s and takes a 12 byte push (SWI frame on
        // S, handler pshu on U), so keep it inside the data block.
        // I/F start clear so the handler frame shows what the SWI set.
        rand32    = {$random(seed)}; // {} = unsigned
        stack_ptr = `asm_data_addr + 16'd12 +
                    (rand32 % (`asm_data_block_end - `asm_data_addr - 16'd12 + 1));
        write_tb_mem8p( `asm_init_cc, rand32[23:16] & 8'hAF); $display("clearing I/F in the CC stack intialization value");
        write_tb_mem16p(`asm_init_u_s, stack_ptr); $display("setting U/S stack intialization value inside the data block");
        write_tb_mem16p(`asm_init_pc,`asm_code_under_test); $display("setting PC stack intialization value to `asm_code_under_test");


        ///////////////// Initialize Reset & Interrupt Vectors
        //
        write_reset_vector(stack_ptr_sel);
        write_interrupt_vectors(1'b0);


        ///////////////// Copy testbench program into model and DUT memory
        //
        copy_tb_mem((instr_idx == 0) && (rand_itr_idx == 1)); // full copy once, RAMs start X


        ///////////////// Reset DUT and Model
        //
        $display("[TB: tc_dv_swi_instr] Resetting DUT and Model");
        reset = 1'b1;
        wait_clk_cycles(4);


        ///////////////// Ensure the output port are cleared
        //
        $display("[TB: tc_dv_swi_instr] Waiting for output ports of Model and DUT to clear...");
        wait_bits_clear(8'hFF, `TEST_SWI_RESET_CYCLES, error_cnt);


        ///////////////// Release Reset and begin testcase
        //
        $display("[TB: tc_dv_swi_instr] Release reset and begin testcase!");
        reset = 1'b0;


        ///////////////// Waiting for indication of begining of code under test
        //
        $display("[TB: tc_dv_swi_instr] Waiting for Model and DUT to indicate begining of code under test...");
        wait_bits_set(8'h01, `TEST_SWI_START_CYCLES, error_cnt);


        ///////////////// Waiting for indication of completed code under test
        //
        $display("[TB: tc_dv_swi_instr] Waiting for Model and DUT to indicate completion of code under test...");
        wait_bits_set(8'h02, `TEST_SWI_FINISH_CYCLES, error_cnt);

        wait_clk_cycles(4); // wait a few cycles to capture the output port in waveform dump

        error_cnt += `model_error; //add model error to error count


        $display("[TB: tc_dv_swi_instr] Resetting DUT and Model");
        reset = 1'b1;
        wait_clk_cycles(4);

        ///////////////// Running a diff on the memories
        //
        $display("[TB: tc_dv_swi_instr] Comparing DUT memory and Model memory...");
        error_cnt += mem_diff_cnt(1'b0, 1'b0);


        ///////////////// Test PASS / FAIL summary
        //
        if (error_cnt == 0) begin
          $write("[TB: tc_dv_swi_instr] Test PASS for iteration %0d of %0d for ", rand_itr_idx, rand_itr_total);
          print_opcode_info(prebyte, opcode, 1'b1);
          pass_test_cnt++;
        end else begin
          $display("[TB: tc_dv_swi_instr] ERROR count: %0d", error_cnt);
          $write("[TB; tc_dv_swi_instr] Test FAIL for iteration %0d of %0d for ", rand_itr_idx, rand_itr_total);
          print_opcode_info(prebyte, opcode, 1'b1);
          save_tb_mem("tc_dv_swi_instr",prebyte,opcode,rand_itr_idx);
          $display("[TB: tc_dv_swi_instr] Exiting randomization iteration loop... ");
          fail_test_cnt++;
        end


        rand_itr_idx++;
      end
    end
  end
  endtask

