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
// Description: Testcase: GPI / GPO ports, SOC_CFG and reserved I/O space
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 01.01.2027 - Kevin Phillipson
//   File created
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////////////////////
//                     GPIO Testcase (random accesses)
/////////////////////////////////////////////////////////////////////////////
//
//   code_under_test:
//     SOC_CFG = 1, read it and the ROM reset vector
//     SOC_CFG = 0, read it and the RAM reset vector
//     <16-bit write and read of every GPO port>
//     <random 8/16-bit writes and reads, aligned or not, FF0C - FF1F>
//     <8-bit  read of every byte,  FF0C - FF1F and the reserved bytes below>
//     <16-bit read of every word,  FF0C - FF1F>
//     jmp   done_s_ptr
//
// Every read is stored to a buffer. The model shares the map and the port
// RTL with the DUT, so the buffer and the GPO pins are also checked against
// values worked out here.
//
// GPO_PORT_4 holds the start / done flags, so its bits [1:0] are always
// written as 01. The code must end below FC00, where the ROM overlay starts.

  `define TEST_GPIO_RESET_CYCLES   40   // (16  nominal)
  `define TEST_GPIO_START_CYCLES   200  // (20  nominal)
  `define TEST_GPIO_FINISH_CYCLES  4000 // (600 nominal)
  `define TEST_GPIO_RAND_OPS       32
  `define TEST_GPIO_BUF            (`asm_data_block_end - 16'h0100)
  `define TEST_GPIO_ROM_START      16'hFC00 // also the ROM reset vector
  `define TEST_GPIO_FIRST          16'hFF0C
  `define TEST_GPIO_LAST           `asm_GPI_PORT_0

  reg [47:0] gpio_exp_gpo;          // expected GPO_PORT_5 down to GPO_PORT_0
  reg  [7:0] gpio_exp_buf [0:255];  // expected read buffer
  reg [15:0] gpio_exp_adr [0:255];  // address each buffer byte was read from
  integer    gpio_buf_cnt;

  ////////////////////////////////////////////////////////////////////////////
  // Expected I/O Read Data (SOC_CFG is checked separately)
  ////////////////////////////////////////////////////////////////////////////
  function [7:0] gpio_exp_rd(input [15:0] adr);
  begin
    if ((adr >= `asm_GPI_PORT_5) && (adr <= `asm_GPI_PORT_0)) begin
      gpio_exp_rd = gpi_ports[8*(`asm_GPI_PORT_0 - adr) +: 8];
    end else if ((adr >= `asm_GPO_PORT_5) && (adr <= `asm_GPO_PORT_0)) begin
      gpio_exp_rd = gpio_exp_gpo[8*(`asm_GPO_PORT_0 - adr) +: 8];
    end else begin
      gpio_exp_rd = 8'h00; // reserved
    end
  end
  endfunction


  ////////////////////////////////////////////////////////////////////////////
  // Add One Expected Buffer Byte
  ////////////////////////////////////////////////////////////////////////////
  task gpio_expect(input [15:0] adr, input [7:0] dat);
  begin
    gpio_exp_adr[gpio_buf_cnt] = adr;
    gpio_exp_buf[gpio_buf_cnt] = dat;
    gpio_buf_cnt = gpio_buf_cnt + 1;
  end
  endtask


  ////////////////////////////////////////////////////////////////////////////
  // Write Code: Load adr, Store to the Buffer
  ////////////////////////////////////////////////////////////////////////////
  task gpio_read(input is_16b, input [15:0] adr, input [15:0] exp_dat, inout reg [15:0] addr_ptr);
  begin
    write_opcode(8'h00, is_16b ? 8'hFC : 8'hB6, addr_ptr, 1'b0);  // LDD > / LDA >
    write_tb_mem16p(addr_ptr, adr); addr_ptr += 2; $display("expect 0x%4x", exp_dat);
    write_opcode(8'h00, is_16b ? 8'hFD : 8'hB7, addr_ptr, 1'b0);  // STD > / STA >
    write_tb_mem16p(addr_ptr, `TEST_GPIO_BUF + gpio_buf_cnt); addr_ptr += 2; $display("buffer");
    if (is_16b) begin
      gpio_expect(adr, exp_dat[15:8]);
    end
    gpio_expect(adr + is_16b, exp_dat[7:0]);
  end
  endtask


  ////////////////////////////////////////////////////////////////////////////
  // Write Code: Load Immediate, Store to adr
  ////////////////////////////////////////////////////////////////////////////
  task gpio_write(input is_16b, input [15:0] adr, input [15:0] dat, inout reg [15:0] addr_ptr);
    reg [15:0] wr_dat;
    reg [15:0] byte_adr;
    integer    byte_idx;
  begin
    wr_dat = dat;
    for (byte_idx = 0; byte_idx <= is_16b; byte_idx++) begin // low byte first
      byte_adr = adr + is_16b - byte_idx;
      if (byte_adr == `asm_GPO_PORT_4) begin
        wr_dat[8*byte_idx +: 2] = 2'b01;
      end
      if ((byte_adr >= `asm_GPO_PORT_5) && (byte_adr <= `asm_GPO_PORT_0)) begin
        gpio_exp_gpo[8*(`asm_GPO_PORT_0 - byte_adr) +: 8] = wr_dat[8*byte_idx +: 8];
      end
    end
    //
    write_opcode(8'h00, is_16b ? 8'hCC : 8'h86, addr_ptr, 1'b0);  // LDD # / LDA #
    if (is_16b) begin
      write_tb_mem16p(addr_ptr, wr_dat); addr_ptr += 2; $display("data");
    end else begin
      write_tb_mem8p(addr_ptr++, wr_dat[7:0]); $display("data");
    end
    write_opcode(8'h00, is_16b ? 8'hFD : 8'hB7, addr_ptr, 1'b0);  // STD > / STA >
    write_tb_mem16p(addr_ptr, adr); addr_ptr += 2; $display("I/O write");
  end
  endtask


  ////////////////////////////////////////////////////////////////////////////
  // Test GPIO
  ////////////////////////////////////////////////////////////////////////////
  task tc_dv_gpio;

    reg [15:0] addr_ptr;
    reg [15:0] io_adr;
    reg [31:0] rand32;
    reg        is_16b;
    reg  [7:0] dut_byte;

    integer idx;
    integer error_cnt;
    integer rand_itr_idx;


  begin
    $display("[TB: tc_dv_gpio]");
    $display("[TB: tc_dv_gpio]");
    $display("[TB: tc_dv_gpio] ////////////////////////////////////////////////////////////////////");
    $display("[TB: tc_dv_gpio] // Testcase GPIO");
    $display("[TB: tc_dv_gpio] ////////////////////////////////////////////////////////////////////");

    rand_itr_idx = 1;
    error_cnt = 0;
    while ((rand_itr_idx <= rand_itr_total) && (error_cnt == 0)) begin

      $display("[TB: tc_dv_gpio]");
      $display("[TB: tc_dv_gpio] Random Iteration %0d of %0d", rand_itr_idx, rand_itr_total);


      ///////////////// Loading testbench template
      //
      if (rand_itr_idx == 1) begin
        $display("[TB: tc_dv_gpio] Loading testbench template: %0s", hex_file);
        $readmemh(hex_file,`tb_mem);
      end else begin
        $display("[TB: tc_dv_gpio] Skip loading testbench template for subsequent randomization iterations");
      end


      ///////////////// Randomizing data block
      //
      random_block_p(`asm_code_under_test,`asm_data_block_last_byte);
      $display("writing random data from `asm_code_under_test to `asm_data_block_last_byte");


      ///////////////// Write random data to stack, I/O space (RAM below it) & vector table
      //
      random_block_p(`asm_stack_end, 16'hFFFF);
      $display("writing random data to stack & vector table *** This includes processor initalization state! ***");


      ///////////////// Drive the input pins, every port different and not 0
      //
      for (idx = 0; idx < 6; idx++) begin
        rand32 = {$random(seed)};
        gpi_ports[8*idx +: 8] = {rand32[4:0], 3'd1 + idx[2:0]};
      end
      $display("[TB: tc_dv_gpio] GPI_PORT_5 - GPI_PORT_0 pins = 0x%12x", gpi_ports);


      ///////////////// Write code under test
      //
      gpio_buf_cnt = 0;
      gpio_exp_gpo = 48'h00_01_00_00_00_00; // start flag is set by the template
      addr_ptr     = `asm_code_under_test;
      //
      // SOC_CFG and the ROM overlay
      gpio_write(1'b0, `asm_SOC_CFG, 16'h00FF, addr_ptr);
      gpio_read( 1'b0, `asm_SOC_CFG, 16'h0001, addr_ptr);
      gpio_read( 1'b1, `asm_reset_vector, `TEST_GPIO_ROM_START, addr_ptr);
      gpio_write(1'b0, `asm_SOC_CFG, 16'h00FE, addr_ptr);
      gpio_read( 1'b0, `asm_SOC_CFG, 16'h0000, addr_ptr);
      gpio_read( 1'b1, `asm_reset_vector, `asm_start_s_ptr, addr_ptr);
      //
      // Every output port gets its own non zero value (GPO_PORT_4 gets 5, flags = 01)
      for (io_adr = `asm_GPO_PORT_5; io_adr <= `asm_GPO_PORT_0; io_adr = io_adr + 16'd2) begin
        idx    = `asm_GPO_PORT_0 - io_adr;
        rand32 = {$random(seed)};
        gpio_write(1'b1, io_adr, {rand32[9:5], 3'd1 + idx[2:0], rand32[4:0], idx[2:0]}, addr_ptr);
        gpio_read( 1'b1, io_adr, {gpio_exp_rd(io_adr), gpio_exp_rd(io_adr+16'd1)}, addr_ptr);
      end
      //
      // Random accesses
      for (idx = 0; idx < `TEST_GPIO_RAND_OPS; idx++) begin
        rand32 = {$random(seed)};
        io_adr = `TEST_GPIO_FIRST + (rand32[30:16] % (`TEST_GPIO_LAST - `TEST_GPIO_FIRST + 1));
        is_16b = rand32[31] & (io_adr != `TEST_GPIO_LAST);
        rand32 = {$random(seed)};
        if (rand32[31:30] == 2'b00) begin
          gpio_read(is_16b, io_adr, is_16b ? {gpio_exp_rd(io_adr), gpio_exp_rd(io_adr+16'd1)} : {8'h00, gpio_exp_rd(io_adr)}, addr_ptr);
        end else begin
          gpio_write(is_16b, io_adr, rand32[15:0], addr_ptr);
        end
      end
      //
      // Read everything back
      for (io_adr = `TEST_GPIO_FIRST; io_adr <= `TEST_GPIO_LAST; io_adr = io_adr + 16'd1) begin
        gpio_read(1'b0, io_adr, {8'h00, gpio_exp_rd(io_adr)}, addr_ptr);
      end
      for (io_adr = `TEST_GPIO_FIRST; io_adr <= `TEST_GPIO_LAST; io_adr = io_adr + 16'd2) begin
        gpio_read(1'b1, io_adr, {gpio_exp_rd(io_adr), gpio_exp_rd(io_adr+16'd1)}, addr_ptr);
      end
      gpio_read(1'b0, 16'hFF01, 16'h0000, addr_ptr);
      gpio_read(1'b0, 16'hFF07, 16'h0000, addr_ptr);
      gpio_read(1'b1, 16'hFF08, 16'h0000, addr_ptr);
      $display(" *** CODE UNDER TEST *** ");


      ///////////////// Write JMP opcode & program done address
      //
      write_jump_done(1'b0, addr_ptr);
      if (addr_ptr > `TEST_GPIO_ROM_START) begin
        $display("[TB: tc_dv_gpio] ERROR: code under test ends at 0x%4x, inside the ROM overlay", addr_ptr);
        error_cnt++;
      end


      ///////////////// Initialize the processor state on the stack
      //
      write_tb_mem16p(`asm_init_pc, `asm_code_under_test);  $display("setting PC stack intialization value to `asm_code_under_test");


      ///////////////// Initialize Reset & Interrupt Vectors
      //
      write_reset_vector(1'b0);
      write_interrupt_vectors(1'b0);


      ///////////////// Copy testbench program into model and DUT memory
      //
      copy_tb_mem(rand_itr_idx == 1); // full copy once, RAMs start X


      ///////////////// Reset DUT and Model
      //
      $display("[TB: tc_dv_gpio] Resetting DUT and Model");
      reset = 1'b1;
      wait_clk_cycles(4);


      ///////////////// Ensure the output port are cleared
      //
      $display("[TB: tc_dv_gpio] Waiting for output ports of Model and DUT to clear...");
      wait_bits_clear(8'hFF, `TEST_GPIO_RESET_CYCLES, error_cnt);


      ///////////////// Release Reset and begin testcase
      //
      // Once out of reset a released ROM enable keeps its forced 0 until the
      // code writes SOC_CFG, so the test still boots from RAM.
      $display("[TB: tc_dv_gpio] Release reset and begin testcase!");
      reset = 1'b0;
      wait (tb_rst_sync == 1'b0);
      release `dut_rom_enable;
      release `model_rom_enable;


      ///////////////// Waiting for indication of begining of code under test
      //
      $display("[TB: tc_dv_gpio] Waiting for Model and DUT to indicate begining of code under test...");
      wait_bits_set(8'h01, `TEST_GPIO_START_CYCLES, error_cnt);


      ///////////////// Waiting for indication of completed code under test
      //
      $display("[TB: tc_dv_gpio] Waiting for Model and DUT to indicate completion of code under test...");
      wait_bits_set(8'h02, `TEST_GPIO_FINISH_CYCLES, error_cnt);

      wait_clk_cycles(4); // wait a few cycles to capture the output port in waveform dump

      error_cnt += `model_error; //add model error to error count


      ///////////////// Output pins (before reset clears them)
      //
      gpio_exp_gpo[39:32] = gpio_exp_gpo[39:32] + 8'd1; // done flag: INC GPO_PORT_4
      if (dut_gpo_ports !== gpio_exp_gpo) begin
        $display("[TB: tc_dv_gpio] ERROR: DUT GPO pins = 0x%12x, expected 0x%12x", dut_gpo_ports, gpio_exp_gpo);
        error_cnt++;
      end
      if (model_gpo_ports !== gpio_exp_gpo) begin
        $display("[TB: tc_dv_gpio] ERROR: Model GPO pins = 0x%12x, expected 0x%12x", model_gpo_ports, gpio_exp_gpo);
        error_cnt++;
      end


      $display("[TB: tc_dv_gpio] Resetting DUT and Model");
      force `dut_rom_enable   = 1'b0; // reset would turn the ROM back on
      force `model_rom_enable = 1'b0;
      reset = 1'b1;
      wait_clk_cycles(4);

      ///////////////// Running a diff on the memories
      //
      $display("[TB: tc_dv_gpio] Comparing DUT memory and Model memory...");
      error_cnt += mem_diff_cnt(1'b0, 1'b0);


      ///////////////// Fixed results (the model shares the map)
      //
      for (idx = 0; idx < gpio_buf_cnt; idx++) begin
        dut_byte = read_dut_mem8(`TEST_GPIO_BUF + idx - `TURBO9_TB_MEM_FIRST_ADDR);
        if (dut_byte !== gpio_exp_buf[idx]) begin
          $display("[TB: tc_dv_gpio] ERROR: read %0d of 0x%4x = 0x%2x, expected 0x%2x", idx, gpio_exp_adr[idx], dut_byte, gpio_exp_buf[idx]);
          error_cnt++;
        end
      end


      ///////////////// Test PASS / FAIL summary
      //
      if (error_cnt == 0) begin
        $display("[TB: tc_dv_gpio] Test PASS for iteration %0d of %0d", rand_itr_idx, rand_itr_total);
        pass_test_cnt++;
      end else begin
        $display("[TB: tc_dv_gpio] ERROR count: %0d", error_cnt);
        $display("[TB; tc_dv_gpio] Test FAIL for iteration %0d of %0d", rand_itr_idx, rand_itr_total);
        save_tb_mem("tc_dv_gpio", 8'h00, 8'h00, rand_itr_idx);
        $display("[TB: tc_dv_gpio] Exiting randomization iteration loop... ");
        fail_test_cnt++;
      end


      rand_itr_idx++;
    end
  end
  endtask
