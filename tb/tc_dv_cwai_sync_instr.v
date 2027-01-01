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
// Description: Testcase: CWAI/SYNC waits under random IRQ/FIRQ/NMI and pulses
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 12.29.2026 - Kevin Phillipson
//   File created
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////////////////////
//                  CWAI/SYNC Wait Interrupt Testcase
/////////////////////////////////////////////////////////////////////////////
// Code under test is 12 random picks of INC [>ptr], CWAI #imm and SYNC, then
// JMP to done, with a random CC (I/F included). INC [>ptr] is 3+ clocks on
// both sides, so a short IRQ/FIRQ pulse at its start is dropped on both.
// ptr and its target sit at the data block start, below the handler frames. The irq agent drives random
// IRQ/FIRQ/NMI levels and 1-clock pulses per event (boundary or wait start),
// and its watchdog NMI wakes any wait nothing else does. Handler frames on U
// show what was taken where.

  `define TEST_IRQ_WAIT_RESET_CYCLES   40   // (16   nominal)
  `define TEST_IRQ_WAIT_START_CYCLES   200  // (100  nominal)
  `define TEST_IRQ_WAIT_FINISH_CYCLES  5000 // (1000 nominal)
  `define TEST_IRQ_WAIT_SLOTS          12

  ////////////////////////////////////////////////////////////////////////////
  // Test CWAI/SYNC Waits with Interrupts
  ////////////////////////////////////////////////////////////////////////////
  task tc_dv_cwai_sync_instr;

    reg [15:0] addr_ptr;
    reg [31:0] rand32;
    reg [63:0] inc_mask; // bit k = INC [>ptr] at code_under_test+k

    integer slot_idx;
    integer error_cnt;
    integer rand_itr_idx;


  begin
    $display("[TB: tc_dv_cwai_sync_instr]");
    $display("[TB: tc_dv_cwai_sync_instr]");
    $display("[TB: tc_dv_cwai_sync_instr] ////////////////////////////////////////////////////////////////////");
    $display("[TB: tc_dv_cwai_sync_instr] // Testcase CWAI/SYNC waits, %0d random slots", `TEST_IRQ_WAIT_SLOTS);
    $display("[TB: tc_dv_cwai_sync_instr] ////////////////////////////////////////////////////////////////////");

    rand_itr_idx = 1;
    error_cnt = 0;
    while ((rand_itr_idx <= rand_itr_total) && (error_cnt == 0)) begin

      $display("[TB: tc_dv_cwai_sync_instr]");
      $display("[TB: tc_dv_cwai_sync_instr] Random Iteration %0d of %0d", rand_itr_idx, rand_itr_total);


      ///////////////// Loading testbench template
      //
      if (rand_itr_idx == 1) begin
        $display("[TB: tc_dv_cwai_sync_instr] Loading testbench template: %0s", hex_file);
        $readmemh(hex_file,`tb_mem);
      end else begin
        $display("[TB: tc_dv_cwai_sync_instr] Skip loading testbench template for subsequent randomization iterations");
      end


      ///////////////// Randomizing data block
      //
      random_block_p(`asm_code_under_test,`asm_data_block_last_byte);
      $display("writing random data from `asm_code_under_test to `asm_data_block_last_byte");


      ///////////////// Point ptr at the byte after it
      //
      write_tb_mem16p(`asm_data_addr, `asm_data_addr + 16'd2); $display("setting ptr at `asm_data_addr to its INC target");


      ///////////////// Write random INC/CWAI/SYNC slots under test
      //
      addr_ptr = `asm_code_under_test;
      inc_mask = 64'h0;
      for (slot_idx = 0; slot_idx < `TEST_IRQ_WAIT_SLOTS; slot_idx++) begin
        rand32 = {$random(seed)}; // {} = unsigned
        case (rand32 % 3)
          0: begin
            inc_mask[addr_ptr - `asm_code_under_test] = 1'b1;
            write_opcode(8'h00, 8'h6C, addr_ptr, 1'b0); // INC [>ptr]
            write_tb_mem8(addr_ptr++, 8'h9F);
            write_tb_mem16(addr_ptr, `asm_data_addr);
            addr_ptr += 2;
            $display(" [$%4x]", `asm_data_addr);
          end
          1: begin
            write_opcode(8'h00, 8'h3C, addr_ptr, 1'b0); // CWAI #imm
            write_tb_mem8p(addr_ptr++, rand32[15:8]);
            $display(" #$%2x", rand32[15:8]);
          end
          default: write_opcode(8'h00, 8'h13, addr_ptr, 1'b1); // SYNC
        endcase
      end
      $display(" *** CODE UNDER TEST *** ");


      ///////////////// Write JMP opcode & program done address
      //
      write_jump_done(1'b0, addr_ptr);


      ///////////////// Write random data to stack & vector table
      //
      random_block_p(`asm_stack_end, 16'hFFFF);
      $display("writing random data to stack & vector table *** This includes processor initalization state! ***");


      ///////////////// Initialize the processor state on the stack
      //
      write_tb_mem16p(`asm_init_u_s, `asm_data_block_end);  $display("setting U to `asm_data_block_end for the handler frames");
      write_tb_mem16p(`asm_init_pc,  `asm_code_under_test); $display("setting PC stack intialization value to `asm_code_under_test");


      ///////////////// Initialize Reset & Interrupt Vectors, load the agent
      //
      write_reset_vector(1'b0);
      write_interrupt_vectors(1'b0);
      I_tb_dv_irq_agent.irq_agent_load(1'b1, seed);
      I_tb_dv_irq_agent.irq_agent_pulse_load(inc_mask, seed);


      ///////////////// Copy testbench program into model and DUT memory
      //
      copy_tb_mem(rand_itr_idx == 1); // full copy once, RAMs start X


      ///////////////// Reset DUT and Model
      //
      $display("[TB: tc_dv_cwai_sync_instr] Resetting DUT and Model");
      reset = 1'b1;
      wait_clk_cycles(4);


      ///////////////// Ensure the output port are cleared
      //
      $display("[TB: tc_dv_cwai_sync_instr] Waiting for output ports of Model and DUT to clear...");
      wait_bits_clear(8'hFF, `TEST_IRQ_WAIT_RESET_CYCLES, error_cnt);


      ///////////////// Release Reset and begin testcase
      //
      $display("[TB: tc_dv_cwai_sync_instr] Release reset and begin testcase!");
      reset = 1'b0;


      ///////////////// Waiting for indication of begining of code under test
      //
      $display("[TB: tc_dv_cwai_sync_instr] Waiting for Model and DUT to indicate begining of code under test...");
      wait_bits_set(8'h01, `TEST_IRQ_WAIT_START_CYCLES, error_cnt);


      ///////////////// Waiting for indication of completed code under test
      //
      $display("[TB: tc_dv_cwai_sync_instr] Waiting for Model and DUT to indicate completion of code under test...");
      wait_bits_set(8'h02, `TEST_IRQ_WAIT_FINISH_CYCLES, error_cnt);

      wait_clk_cycles(4); // wait a few cycles to capture the output port in waveform dump

      error_cnt += `model_error; //add model error to error count


      $display("[TB: tc_dv_cwai_sync_instr] Resetting DUT and Model");
      reset = 1'b1;
      wait_clk_cycles(4);

      ///////////////// Running a diff on the memories
      //
      $display("[TB: tc_dv_cwai_sync_instr] Comparing DUT memory and Model memory...");
      error_cnt += mem_diff_cnt(1'b0, 1'b0);


      ///////////////// Test PASS / FAIL summary
      //
      if (error_cnt == 0) begin
        $display("[TB: tc_dv_cwai_sync_instr] Test PASS for iteration %0d of %0d", rand_itr_idx, rand_itr_total);
        pass_test_cnt++;
      end else begin
        $display("[TB: tc_dv_cwai_sync_instr] ERROR count: %0d", error_cnt);
        $display("[TB; tc_dv_cwai_sync_instr] Test FAIL for iteration %0d of %0d", rand_itr_idx, rand_itr_total);
        save_tb_mem("tc_dv_cwai_sync_instr", 8'h00, 8'h13, rand_itr_idx);
        $display("[TB: tc_dv_cwai_sync_instr] Exiting randomization iteration loop... ");
        fail_test_cnt++;
      end


      rand_itr_idx++;
    end

    I_tb_dv_irq_agent.irq_agent_load(1'b0, seed); // leave the pins quiet for the next testcase
  end
  endtask
