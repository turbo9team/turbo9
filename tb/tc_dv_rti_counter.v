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
// Copyright (c) 2020-2026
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
// Description: Testcase: RTI counter IRQs through CWAI and SYNC
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 12.31.2026 - Kevin Phillipson
//   File created
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////////////////////
//                     RTI Counter Testcase (random slots)
/////////////////////////////////////////////////////////////////////////////
// DUT and model run at different speeds, so a tick only lands at the same
// place on both inside a wait. Each run of random slots must finish within
// one RTI period on the model (keep the pool loop free).
//
//   code_under_test:
//     lda   #ctrl            ; RTIR 1-2 | RTIF | RTIE | CNTC | CNTE
//     sta   >rti_cnt_ctrl
//     lda   >rti_cnt         ; FF02: latches CNT[23:0], A = 0
//     ldx   >rti_cnt+2       ; X = latched CNT[15:0]
//     cmpx  >rti_cnt+2       ; FF04 must not relatch
//     bne   *+5
//     inc   >latch_ok
//     ldx   #$0000           ; no raw count in a frame
//     <slots> cwai #imm      ; tick 1, vectors
//     <slots> cwai #imm      ; tick 2, vectors
//     <slots> orcc #$10
//     sync                   ; tick 3, wakes without vectoring
//     clr   >rti_cnt_ctrl    ; stop
//     jmp   done_s_ptr
//
// The model shares rti_counter.v, so the testcase also checks fixed values:
// interrupt_count = 2, latch_ok = 1, and the stopped count is 3 periods.

  `define TEST_RTI_RESET_CYCLES   40    // (16    nominal)
  `define TEST_RTI_START_CYCLES   200   // (20    nominal)
  `define TEST_RTI_FINISH_CYCLES  40000 // (25000 nominal)
  `define TEST_RTI_CTRL           `asm_RTI_CNT_CTRL
  `define TEST_RTI_CNT            `asm_RTI_CNT
  `define TEST_RTI_LATCH_OK       (`asm_data_block_end - 16'h0080) // off the DP page and below the U frames

  ////////////////////////////////////////////////////////////////////////////
  // Test RTI Counter
  ////////////////////////////////////////////////////////////////////////////
  task tc_dv_rti_counter;

    reg [15:0] addr_ptr;
    reg [31:0] rand32;
    reg  [3:0] rti_rate;
    reg  [7:0] dut_byte;

    integer wait_idx;
    integer slot_idx;
    integer error_cnt;
    integer rand_itr_idx;


  begin
    $display("[TB: tc_dv_rti_counter]");
    $display("[TB: tc_dv_rti_counter]");
    $display("[TB: tc_dv_rti_counter] ////////////////////////////////////////////////////////////////////");
    $display("[TB: tc_dv_rti_counter] // Testcase RTI counter");
    $display("[TB: tc_dv_rti_counter] ////////////////////////////////////////////////////////////////////");

    rand_itr_idx = 1;
    error_cnt = 0;
    while ((rand_itr_idx <= rand_itr_total) && (error_cnt == 0)) begin

      $display("[TB: tc_dv_rti_counter]");
      $display("[TB: tc_dv_rti_counter] Random Iteration %0d of %0d", rand_itr_idx, rand_itr_total);


      ///////////////// Loading testbench template
      //
      if (rand_itr_idx == 1) begin
        $display("[TB: tc_dv_rti_counter] Loading testbench template: %0s", hex_file);
        $readmemh(hex_file,`tb_mem);
      end else begin
        $display("[TB: tc_dv_rti_counter] Skip loading testbench template for subsequent randomization iterations");
      end


      ///////////////// Randomizing data block
      //
      random_block_p(`asm_code_under_test,`asm_data_block_last_byte);
      $display("writing random data from `asm_code_under_test to `asm_data_block_last_byte");
      write_tb_mem8p(`TEST_RTI_LATCH_OK, 8'h00); $display("clearing latch_ok");


      ///////////////// Write code under test
      //
      rand32   = {$random(seed)};
      rti_rate = 4'd1 + rand32[0]; // 2^11 or 2^13 clocks
      addr_ptr = `asm_code_under_test;
      write_opcode(8'h00, 8'h86, addr_ptr, 1'b0);              // LDA #
      write_tb_mem8p(addr_ptr++, {rti_rate, 4'hF}); $display("RTIR %0d | RTIF | RTIE | CNTC | CNTE", rti_rate);
      write_opcode(8'h00, 8'hB7, addr_ptr, 1'b0);              // STA >
      write_tb_mem16p(addr_ptr, `TEST_RTI_CTRL); addr_ptr += 2; $display("rti_cnt_ctrl");
      write_opcode(8'h00, 8'hB6, addr_ptr, 1'b0);              // LDA >
      write_tb_mem16p(addr_ptr, `TEST_RTI_CNT); addr_ptr += 2; $display("rti_cnt (latch)");
      write_opcode(8'h00, 8'hBE, addr_ptr, 1'b0);              // LDX >
      write_tb_mem16p(addr_ptr, `TEST_RTI_CNT+16'd2); addr_ptr += 2; $display("rti_cnt+2");
      write_opcode(8'h00, 8'hBC, addr_ptr, 1'b0);              // CMPX >
      write_tb_mem16p(addr_ptr, `TEST_RTI_CNT+16'd2); addr_ptr += 2; $display("rti_cnt+2");
      write_opcode(8'h00, 8'h26, addr_ptr, 1'b0);              // BNE *+5
      write_tb_mem8p(addr_ptr++, 8'h03); $display("over INC");
      write_opcode(8'h00, 8'h7C, addr_ptr, 1'b0);              // INC >
      write_tb_mem16p(addr_ptr, `TEST_RTI_LATCH_OK); addr_ptr += 2; $display("latch_ok");
      write_opcode(8'h00, 8'h8E, addr_ptr, 1'b0);              // LDX #
      write_tb_mem16p(addr_ptr, 16'h0000); addr_ptr += 2; $display("clear the raw count");
      for (wait_idx = 0; wait_idx < 3; wait_idx++) begin
        rand32 = {$random(seed)};
        for (slot_idx = 0; slot_idx < (2 + (rand32 % 5)); slot_idx++) begin
          write_rand_pool_instr(addr_ptr);
        end
        rand32 = {$random(seed)};
        if (wait_idx < 2) begin
          write_opcode(8'h00, 8'h3C, addr_ptr, 1'b0);          // CWAI #, I cleared
          write_tb_mem8p(addr_ptr++, rand32[7:0] & 8'hEF); $display("tick %0d, vectors", wait_idx+1);
        end else begin
          write_opcode(8'h00, 8'h1A, addr_ptr, 1'b0);          // ORCC #
          write_tb_mem8p(addr_ptr++, 8'h10); $display("mask IRQ");
          write_opcode(8'h00, 8'h13, addr_ptr, 1'b1);          // SYNC, tick 3 wakes without vectoring
        end
      end
      write_opcode(8'h00, 8'h7F, addr_ptr, 1'b0);              // CLR >
      write_tb_mem16p(addr_ptr, `TEST_RTI_CTRL); addr_ptr += 2; $display("rti_cnt_ctrl (stop)");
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
      write_tb_mem8p( `asm_init_dp,  `asm_data_addr >> 8);   $display("setting DP to the data block page");
      write_tb_mem16p(`asm_init_u_s, `asm_data_block_end);   $display("setting U to `asm_data_block_end for the handler frames");
      write_tb_mem16p(`asm_init_pc,  `asm_code_under_test);  $display("setting PC stack intialization value to `asm_code_under_test");


      ///////////////// Initialize Reset & Interrupt Vectors (IRQ to the RTI handler)
      //
      write_reset_vector(1'b0);
      write_interrupt_vectors(1'b0);
      write_tb_mem16p(`asm_irq_vector, `asm_interrupt_handler_rti_irq); $display("IRQ vector to the RTI handler");


      ///////////////// Copy testbench program into model and DUT memory
      //
      copy_tb_mem(rand_itr_idx == 1); // full copy once, RAMs start X


      ///////////////// Reset DUT and Model
      //
      $display("[TB: tc_dv_rti_counter] Resetting DUT and Model");
      reset = 1'b1;
      wait_clk_cycles(4);


      ///////////////// Ensure the output port are cleared
      //
      $display("[TB: tc_dv_rti_counter] Waiting for output ports of Model and DUT to clear...");
      wait_bits_clear(8'hFF, `TEST_RTI_RESET_CYCLES, error_cnt);


      ///////////////// Release Reset and begin testcase
      //
      $display("[TB: tc_dv_rti_counter] Release reset and begin testcase!");
      reset = 1'b0;


      ///////////////// Waiting for indication of begining of code under test
      //
      $display("[TB: tc_dv_rti_counter] Waiting for Model and DUT to indicate begining of code under test...");
      wait_bits_set(8'h01, `TEST_RTI_START_CYCLES, error_cnt);


      ///////////////// Waiting for indication of completed code under test
      //
      $display("[TB: tc_dv_rti_counter] Waiting for Model and DUT to indicate completion of code under test...");
      wait_bits_set(8'h02, `TEST_RTI_FINISH_CYCLES, error_cnt);

      wait_clk_cycles(4); // wait a few cycles to capture the output port in waveform dump

      error_cnt += `model_error; //add model error to error count


      ///////////////// Stopped count is 3 periods (before reset clears it)
      //
      if ((`dut_cycle_cnt >> (9 + 2*rti_rate)) !== 3) begin
        $display("[TB: tc_dv_rti_counter] ERROR: DUT count 0x%8x is not 3 periods of 2^%0d", `dut_cycle_cnt, 9 + 2*rti_rate);
        error_cnt++;
      end
      if ((`model_cycle_cnt >> (9 + 2*rti_rate)) !== 3) begin
        $display("[TB: tc_dv_rti_counter] ERROR: Model count 0x%8x is not 3 periods of 2^%0d", `model_cycle_cnt, 9 + 2*rti_rate);
        error_cnt++;
      end


      $display("[TB: tc_dv_rti_counter] Resetting DUT and Model");
      reset = 1'b1;
      wait_clk_cycles(4);

      ///////////////// Running a diff on the memories
      //
      $display("[TB: tc_dv_rti_counter] Comparing DUT memory and Model memory...");
      error_cnt += mem_diff_cnt(1'b0, 1'b0);


      ///////////////// Fixed results (the model shares rti_counter.v)
      //
      dut_byte = read_dut_mem8(`asm_interrupt_count - `TURBO9_TB_MEM_FIRST_ADDR);
      if (dut_byte !== 8'h02) begin
        $display("[TB: tc_dv_rti_counter] ERROR: interrupt_count = 0x%2x, expected 0x02", dut_byte);
        error_cnt++;
      end
      dut_byte = read_dut_mem8(`TEST_RTI_LATCH_OK - `TURBO9_TB_MEM_FIRST_ADDR);
      if (dut_byte !== 8'h01) begin
        $display("[TB: tc_dv_rti_counter] ERROR: latch_ok = 0x%2x, expected 0x01", dut_byte);
        error_cnt++;
      end


      ///////////////// Test PASS / FAIL summary
      //
      if (error_cnt == 0) begin
        $display("[TB: tc_dv_rti_counter] Test PASS for iteration %0d of %0d", rand_itr_idx, rand_itr_total);
        pass_test_cnt++;
      end else begin
        $display("[TB: tc_dv_rti_counter] ERROR count: %0d", error_cnt);
        $display("[TB; tc_dv_rti_counter] Test FAIL for iteration %0d of %0d", rand_itr_idx, rand_itr_total);
        save_tb_mem("tc_dv_rti_counter", 8'h00, {4'h0, rti_rate}, rand_itr_idx); // opcode field = RTIR
        $display("[TB: tc_dv_rti_counter] Exiting randomization iteration loop... ");
        fail_test_cnt++;
      end


      rand_itr_idx++;
    end
  end
  endtask
