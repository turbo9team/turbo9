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
// Description: Testcase: Random instruction stream with random IRQ/FIRQ/NMI
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 12.27.2026 - Kevin Phillipson
//   File created
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//              Random Instruction Stream Interrupt Testcase
/////////////////////////////////////////////////////////////////////////////
// Code under test is a random stream from a pool with no S/U writes and writes
// only to the direct page; branches and JMP skip an INCA, so taken vs not
// taken and a stale PC after a PC write both show in A. The irq agent
// drives IRQ/FIRQ/NMI. Frames nest on S (FF00 down). The handler frames on U
// (data_block_end down) keep the interrupted X/Y/DP, so timing is in the compare.

  `define TEST_IRQ_RAND_TOTAL_POOL      45
  `define TEST_IRQ_RAND_TOTAL_SEQ       16
  `define TEST_IRQ_RAND_SEQ_INSTR       32
  `define TEST_IRQ_RAND_RESET_CYCLES    40   // (16   nominal)
  `define TEST_IRQ_RAND_START_CYCLES    200  // (100  nominal)
  `define TEST_IRQ_RAND_FINISH_CYCLES   5000 // (1000 nominal)

  ////////////////////////////////////////////////////////////////////////////
  // Test Random Instruction Stream with Interrupts
  ////////////////////////////////////////////////////////////////////////////
  task tc_dv_irq_rand_instr;

    reg [15:0] addr_ptr;
    reg [31:0] rand32;
    reg [31:0] pool_entry;

    integer irq_rand_pool [0:`TEST_IRQ_RAND_TOTAL_POOL-1];
    integer seq_idx;
    integer instr_idx;
    integer error_cnt;

    integer rand_itr_idx;

    reg [ 7:0] prebyte;
    reg [ 7:0] opcode;
    reg [ 7:0] operand;


  begin
    // irq_rand_pool define:
    // [31:24] : Fixed operand : postbyte for TFR/EXG
    // [23:20] : Operand type  : 'h0 = none / 'h1 = imm8 / 'h2 = imm16 / 'h3 = direct
    //                           'h4 = fixed / 'h5 = ANDCC/ORCC imm (half I/F only)
    //                           'h6 = branch/JMP over an INCA
    // [19:16] : unused
    // [15: 8] : Prebyte       : 'h00 = none / 'h10 = Page2 / 'h11 = Page3
    // [ 7: 0] : Opcode

    irq_rand_pool[ 0] = 'h00_5_0_00_1C; // ANDCC #
    irq_rand_pool[ 1] = 'h00_5_0_00_1A; // ORCC  #
    irq_rand_pool[ 2] = 'h00_0_0_00_12; // NOP
    irq_rand_pool[ 3] = 'h00_0_0_00_4C; // INCA
    irq_rand_pool[ 4] = 'h00_0_0_00_5A; // DECB
    irq_rand_pool[ 5] = 'h00_0_0_00_4F; // CLRA
    irq_rand_pool[ 6] = 'h00_0_0_00_50; // NEGB
    irq_rand_pool[ 7] = 'h00_0_0_00_43; // COMA
    irq_rand_pool[ 8] = 'h00_0_0_00_54; // LSRB
    irq_rand_pool[ 9] = 'h00_0_0_00_49; // ROLA
    irq_rand_pool[10] = 'h00_0_0_00_4D; // TSTA
    irq_rand_pool[11] = 'h00_0_0_00_3A; // ABX
    irq_rand_pool[12] = 'h00_0_0_00_1D; // SEX
    irq_rand_pool[13] = 'h00_0_0_00_3D; // MUL
    irq_rand_pool[14] = 'h00_0_0_00_19; // DAA
    irq_rand_pool[15] = 'h00_1_0_00_86; // LDA   #
    irq_rand_pool[16] = 'h00_1_0_00_CB; // ADDB  #
    irq_rand_pool[17] = 'h00_1_0_00_81; // CMPA  #
    irq_rand_pool[18] = 'h00_1_0_00_84; // ANDA  #
    irq_rand_pool[19] = 'h00_2_0_00_CC; // LDD   #
    irq_rand_pool[20] = 'h00_2_0_00_C3; // ADDD  #
    irq_rand_pool[21] = 'h00_2_0_00_8C; // CMPX  #
    irq_rand_pool[22] = 'h00_3_0_00_96; // LDA   <
    irq_rand_pool[23] = 'h00_3_0_00_97; // STA   <
    irq_rand_pool[24] = 'h00_3_0_00_0C; // INC   <
    irq_rand_pool[25] = 'h00_3_0_00_D3; // ADDD  <
    irq_rand_pool[26] = 'h00_6_0_00_20; // BRA   *+3 (over INCA)
    irq_rand_pool[27] = 'h00_6_0_00_27; // BEQ   *+3 (over INCA)
    irq_rand_pool[28] = 'h00_6_0_00_26; // BNE   *+3 (over INCA)
    irq_rand_pool[29] = 'h00_6_0_00_24; // BCC   *+3 (over INCA)
    irq_rand_pool[30] = 'h00_2_0_10_8E; // LDY   #
    irq_rand_pool[31] = 'h00_2_0_10_83; // CMPD  #
    irq_rand_pool[32] = 'h00_2_0_11_83; // CMPU  #
    irq_rand_pool[33] = 'h89_4_0_00_1F; // TFR   A,B
    irq_rand_pool[34] = 'h12_4_0_00_1F; // TFR   X,Y
    irq_rand_pool[35] = 'h01_4_0_00_1F; // TFR   D,X
    irq_rand_pool[36] = 'h89_4_0_00_1E; // EXG   A,B
    irq_rand_pool[37] = 'h12_4_0_00_1E; // EXG   X,Y
    irq_rand_pool[38] = 'h01_4_0_00_1E; // EXG   D,X
    // ANDCC/ORCC listed 3x total: interrupts right after an ANDCC are rare otherwise
    irq_rand_pool[39] = 'h00_5_0_00_1C; // ANDCC #
    irq_rand_pool[40] = 'h00_5_0_00_1C; // ANDCC #
    irq_rand_pool[41] = 'h00_5_0_00_1A; // ORCC  #
    irq_rand_pool[42] = 'h00_5_0_00_1A; // ORCC  #
    irq_rand_pool[43] = 'h00_6_0_00_7E; // JMP   *+4 (over INCA)
    irq_rand_pool[44] = 'h00_6_0_00_7E; // JMP   *+4 (over INCA)


    for (seq_idx = 0; seq_idx < `TEST_IRQ_RAND_TOTAL_SEQ; seq_idx++) begin

      $display("[TB: tc_dv_irq_rand_instr]");
      $display("[TB: tc_dv_irq_rand_instr]");
      $display("[TB: tc_dv_irq_rand_instr] ////////////////////////////////////////////////////////////////////");
      $display("[TB: tc_dv_irq_rand_instr] // Testcase random sequence %0d of %0d", seq_idx+1, `TEST_IRQ_RAND_TOTAL_SEQ);
      $display("[TB: tc_dv_irq_rand_instr] ////////////////////////////////////////////////////////////////////");

      rand_itr_idx = 1;
      error_cnt = 0;
      while ((rand_itr_idx <= rand_itr_total) && (error_cnt == 0)) begin

        $display("[TB: tc_dv_irq_rand_instr]");
        $display("[TB: tc_dv_irq_rand_instr] Random Iteration %0d of %0d for sequence %0d", rand_itr_idx, rand_itr_total, seq_idx+1);


        ///////////////// Loading testbench template
        //
        if ((seq_idx == 0) && (rand_itr_idx == 1)) begin
          $display("[TB: tc_dv_irq_rand_instr] Loading testbench template: %0s", hex_file);
          $readmemh(hex_file,`tb_mem);
        end else begin
          $display("[TB: tc_dv_irq_rand_instr] Skip loading testbench template for subsequent randomization iterations");
        end


        ///////////////// Randomizing data block
        //
        random_block_p(`asm_code_under_test,`asm_data_block_last_byte);
        $display("writing random data from `asm_code_under_test to `asm_data_block_last_byte");


        ///////////////// Write random instruction stream under test
        //
        // Each pick writes the opcode (with prebyte), then its operand by
        // type. The JMP to done follows the last one.
        addr_ptr = `asm_code_under_test;
        for (instr_idx = 0; instr_idx < `TEST_IRQ_RAND_SEQ_INSTR; instr_idx++) begin
          rand32     = {$random(seed)}; // {} = unsigned
          pool_entry = irq_rand_pool[rand32 % `TEST_IRQ_RAND_TOTAL_POOL]; // pick from the pool
          opcode     = pool_entry[ 7: 0];
          prebyte    = pool_entry[15: 8];
          write_opcode(prebyte, opcode, addr_ptr, 1'b0); // no newline, operand prints after
          rand32     = {$random(seed)};                  // fresh bits for the operand
          case (pool_entry[23:20])
            4'h0: $display(""); // inherent: no operand, just end the line
            4'h2: begin         // imm16
              write_tb_mem16(addr_ptr, rand32[15:0]);
              addr_ptr += 2;
              $display(" #$%4x", rand32[15:0]);
            end
            4'h6: begin         // branch/JMP over an INCA (taken skips it)
              if (opcode == 8'h7E) begin
                write_tb_mem16(addr_ptr, addr_ptr + 16'd3);
                addr_ptr += 2;
              end else begin
                write_tb_mem8(addr_ptr++, 8'h01);
              end
              write_tb_mem8(addr_ptr++, 8'h4C);
              $display(" over INCA");
            end
            default: begin // every 8-bit operand type, pick the byte then one write
              case (pool_entry[23:20])
                4'h4:    operand = pool_entry[31:24]; // fixed: TFR/EXG postbyte
                4'h5:    operand = rand32[8]         ? rand32[7:0]            : // ANDCC/ORCC: half random
                                   (opcode == 8'h1C) ? ~(rand32[7:0] & 8'h50) : // clear I/F
                                                        (rand32[7:0] & 8'h50);   // set I/F
                default: operand = rand32[7:0]; // imm8 or direct (DP = data page)
              endcase
              write_tb_mem8(addr_ptr++, operand);
              $display(" $%2x", operand);
            end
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
        rand32 = {$random(seed)};
        write_tb_mem8p( `asm_init_cc,  rand32[7:0] & 8'hAF);   $display("clearing I/F in the CC stack intialization value");
        write_tb_mem8p( `asm_init_dp,  `asm_data_addr >> 8);   $display("setting DP to the data block page");
        write_tb_mem16p(`asm_init_u_s, `asm_data_block_end);   $display("setting U to `asm_data_block_end for the handler frames");
        write_tb_mem16p(`asm_init_pc,  `asm_code_under_test);  $display("setting PC stack intialization value to `asm_code_under_test");


        ///////////////// Initialize Reset & Interrupt Vectors, load the agent
        //
        write_reset_vector(1'b0);
        write_interrupt_vectors(1'b0);
        I_tb_dv_irq_agent.irq_agent_load(1'b1, seed);


        ///////////////// Copy testbench program into model and DUT memory
        //
        copy_tb_mem((seq_idx == 0) && (rand_itr_idx == 1)); // full copy once, RAMs start X


        ///////////////// Reset DUT and Model
        //
        $display("[TB: tc_dv_irq_rand_instr] Resetting DUT and Model");
        reset = 1'b1;
        wait_clk_cycles(4);


        ///////////////// Ensure the output port are cleared
        //
        $display("[TB: tc_dv_irq_rand_instr] Waiting for output ports of Model and DUT to clear...");
        wait_bits_clear(8'hFF, `TEST_IRQ_RAND_RESET_CYCLES, error_cnt);


        ///////////////// Release Reset and begin testcase
        //
        $display("[TB: tc_dv_irq_rand_instr] Release reset and begin testcase!");
        reset = 1'b0;


        ///////////////// Waiting for indication of begining of code under test
        //
        $display("[TB: tc_dv_irq_rand_instr] Waiting for Model and DUT to indicate begining of code under test...");
        wait_bits_set(8'h01, `TEST_IRQ_RAND_START_CYCLES, error_cnt);


        ///////////////// Waiting for indication of completed code under test
        //
        $display("[TB: tc_dv_irq_rand_instr] Waiting for Model and DUT to indicate completion of code under test...");
        wait_bits_set(8'h02, `TEST_IRQ_RAND_FINISH_CYCLES, error_cnt);

        wait_clk_cycles(4); // wait a few cycles to capture the output port in waveform dump

        error_cnt += `model_error; //add model error to error count


        $display("[TB: tc_dv_irq_rand_instr] Resetting DUT and Model");
        reset = 1'b1;
        wait_clk_cycles(4);

        ///////////////// Running a diff on the memories
        //
        $display("[TB: tc_dv_irq_rand_instr] Comparing DUT memory and Model memory...");
        error_cnt += mem_diff_cnt(1'b0, 1'b0);


        ///////////////// Test PASS / FAIL summary
        //
        if (error_cnt == 0) begin
          $display("[TB: tc_dv_irq_rand_instr] Test PASS for iteration %0d of %0d for sequence %0d", rand_itr_idx, rand_itr_total, seq_idx+1);
          pass_test_cnt++;
        end else begin
          $display("[TB: tc_dv_irq_rand_instr] ERROR count: %0d", error_cnt);
          $display("[TB; tc_dv_irq_rand_instr] Test FAIL for iteration %0d of %0d for sequence %0d", rand_itr_idx, rand_itr_total, seq_idx+1);
          save_tb_mem("tc_dv_irq_rand_instr", 8'h00, seq_idx[7:0], rand_itr_idx); // opcode field = sequence
          $display("[TB: tc_dv_irq_rand_instr] Exiting randomization iteration loop... ");
          fail_test_cnt++;
        end


        rand_itr_idx++;
      end
    end

    I_tb_dv_irq_agent.irq_agent_load(1'b0, seed); // leave the pins quiet for the next testcase
  end
  endtask

