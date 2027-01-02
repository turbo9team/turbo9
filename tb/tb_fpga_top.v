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
// Description: FPGA stim bench: a board top level with a UART agent
//
// Boots the board from its ROM, uploads an S19 over the UART and captures the
// console to a file. Non-checking: no reference model, no comparison of what
// the program computed. It reports only testbench-level failures. For real
// verification use tb_dv_top and run_iv_dv.sh.
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 11.28.2026 - Kevin Phillipson
//   Created from tb_stim_top.v and tb_stim_fpga.v
// 01.01.2027 - Kevin Phillipson
//   DUT is a board top level: Arty A7 (default) or Basys 3
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                   FPGA Stim Bench: Top Level
/////////////////////////////////////////////////////////////////////////////
`timescale 1ps/1ps

// The UART agent holds its own t6551 and must run off the DUT's t6551 clock
// and reset so both baud generators stay locked. turbo9_tb_config.vh's
// dut_uart_* macros are rooted two levels too shallow for a board bench.
`define fpga_uart_clk      I_fpga_board.I_fpga_top.I_soc_top.I_t6551.CLK_I
`define fpga_uart_rst      I_fpga_board.I_fpga_top.I_soc_top.I_t6551.RST_I
`define fpga_uart_rx_full  I_fpga_board.I_fpga_top.I_soc_top.I_t6551.rx_data_reg_full
`define fpga_uart_tx_idle  ((I_fpga_board.I_fpga_top.I_soc_top.I_t6551.I_t6551_tx.tx_state_reg == 1'b0) && I_fpga_board.I_fpga_top.I_soc_top.I_t6551.tx_data_reg_empty)
`define fpga_gpo_port      I_fpga_board.I_fpga_top.GPO_PORT_4_O

module tb_fpga_top;

  ///////////////////////////////////////////////////////////////////////////
  // Knobs
  ///////////////////////////////////////////////////////////////////////////
  // 5000 ps = 10 ns = 100 MHz at the pin. fpga_top divides by 2, so the SoC
  // core sees 50 MHz.
  localparam CLK_HALF_PERIOD = 5000;

  localparam RESET_CYCLES    = 16;          // hard reset held, 100 MHz cycles
  localparam TEARDOWN_CYCLES = 16;          // let the agent close its console file

  // UART-bound wait: the upload. Observed worst case is ~194K cycles
  // uploading byte_sieve, and each serial byte costs ~100x the cycles without
  // T6551_FAST.
`ifdef TURBO9_RTL_SIM_T6551_FAST
  localparam UART_TIMEOUT    =   4_000_000;
`else
  localparam UART_TIMEOUT    = 100_000_000;
`endif

  // The uploaded program's own runtime, which is independent of UART speed and
  // orders of magnitude longer: byte_sieve needs far more than any UART wait.
  // tc_dv_run_s19.v uses 300M for the same purpose.
  localparam PROG_TIMEOUT    = 300_000_000;

  // Backstop. Must stay above every timeout above or their diagnostics become
  // unreachable.
  localparam WATCHDOG_CYCLES = 400_000_000;

  ///////////////////////////////////////////////////////////////////////////
  // Signals
  ///////////////////////////////////////////////////////////////////////////
  reg          clk100;        // 100 MHz clock pin
  reg          rst;           // active high hard reset
  reg          tb_done;

  reg          console_en;    // agent: start capturing RX to file
  reg          upload_en;     // agent: start sending the S19 out TX
  reg          monitor_en;    // enable the GPO change display

  reg          gpo_saw_start; // latched GPO $01
  reg          gpo_saw_done;  // latched GPO $02

  integer      error_cnt;
  integer      watchdog_cnt;

  wire         uart_dut_txd;  // board TXD pin   -> agent RXD_PIN_I
  wire         uart_agt_txd;  // agent TXD_PIN_O -> board RXD pin
  wire         uart_cts = ~`fpga_uart_rx_full;
  wire         upload_done;

  wire [ 7:0]  gpo_port = `fpga_gpo_port;

  reg [( 96*8)-1:0] s19_file;
  reg [(128*8)-1:0] vcd_file_name;

  ///////////////////////////////////////////////////////////////////////////
  // Generate Clock
  ///////////////////////////////////////////////////////////////////////////
  initial begin
    clk100 = 1'b0;

    fork
      forever begin
        #CLK_HALF_PERIOD clk100 = ~clk100;
      end
      // Add more clocks here
    join
  end

  ///////////////////////////////////////////////////////////////////////////
  // GPO handshake latches
  ///////////////////////////////////////////////////////////////////////////
  // GPO $01/$02 are the boot ROM's start/done handshake (turbo9_boot.asm
  // call_prog_start / boot_return) and are transient: boot_start clears the
  // port ~14 cycles later. Latch them, never poll the live port.
  initial begin
    gpo_saw_start = 1'b0;
    gpo_saw_done  = 1'b0;
  end

  always @(posedge clk100) begin
    if (gpo_port[0]) gpo_saw_start <= 1'b1;
    if (gpo_port[1]) gpo_saw_done  <= 1'b1;
  end

  ///////////////////////////////////////////////////////////////////////////
  // GPO / LED port display
  ///////////////////////////////////////////////////////////////////////////
  // GPO_PORT_4 drives LEDs on both boards, so echoing it ties the log to what
  // the board shows.
  always @(gpo_port) begin
    if (monitor_en) begin
      $display("[TB: tb_fpga_top      ] GPO_PORT = 0x%02h at %0t", gpo_port, $time);
    end
  end

  ///////////////////////////////////////////////////////////////////////////
  // Dump VCD
  ///////////////////////////////////////////////////////////////////////////
  // Boolean +dump with a self-named file, matching run_iv_dv.sh.
  initial begin
    if ($test$plusargs("dump")) begin
      $sformat(vcd_file_name, "%0s.vcd", "tb_fpga_top");
      $dumpfile(vcd_file_name);
      $dumpvars(0, tb_fpga_top);
    end
  end

  ///////////////////////////////////////////////////////////////////////////
  // Watchdog
  ///////////////////////////////////////////////////////////////////////////
  // Backstop only; every wait below has its own timeout. Reports FAIL itself
  // because it finishes out from under the main block.
  initial begin
    watchdog_cnt = 0;
    while (watchdog_cnt < WATCHDOG_CYCLES) begin
      @(posedge clk100) watchdog_cnt = watchdog_cnt + 1;
    end
    $display("[TB: tb_fpga_top      ]");
    $display("[TB: tb_fpga_top      ] WATCHDOG TIMEOUT after %0d cycles.", WATCHDOG_CYCLES);
    $display("[TB: tb_fpga_top      ] Bench FAIL!");
    $display("[TB: tb_fpga_top      ]");
    $finish();
  end

  ///////////////////////////////////////////////////////////////////////////
  // Testbench "Main"
  ///////////////////////////////////////////////////////////////////////////
  initial begin

    rst         = 1'b1;
    tb_done     = 1'b0;
    console_en  = 1'b0;
    upload_en   = 1'b0;
    monitor_en  = 1'b0;
    error_cnt   = 0;

    $display("[TB: tb_fpga_top      ]");
    $display("[TB: tb_fpga_top      ] ////////////////////////////////////////////////////////////////////");
    $display("[TB: tb_fpga_top      ] //     Turbo9 FPGA Stim Bench Start");
    $display("[TB: tb_fpga_top      ] ////////////////////////////////////////////////////////////////////");
    $display("[TB: tb_fpga_top      ]");

    ///////////// Command line
    //
    s19_file = "";
    if ($value$plusargs("s19_file=%s", s19_file));

    if (s19_file == "") begin
      $display("[TB: tb_fpga_top      ] ERROR no +s19_file= given. This bench requires an S19 image.");
      error_cnt = error_cnt + 1;
    end else begin
      $display("[TB: tb_fpga_top      ] S19 upload : %0s", s19_file);
      $display("[TB: tb_fpga_top      ] Console    : fpga_console.txt");
      $display("[TB: tb_fpga_top      ]");

      ///////////// Reset
      //
      // console_en goes high while reset is asserted: the agent's capture
      // thread blocks on wait(!RST_I) then wait(CONSOLE_EN_I), once only.
      //
      $display("[TB: tb_fpga_top      ] Asserting reset...");
      console_en = 1'b1;
      wait_clk_cycles(RESET_CYCLES);

      rst        = 1'b0;
      monitor_en = 1'b1;
      $display("[TB: tb_fpga_top      ] Reset released. SoC booting from ROM...");

      ///////////// Upload, then follow the boot ROM's handshake
      //
      // upload_en goes high after release so the agent's upload thread has
      // already fallen through its wait(!RST_I).
      //
      upload_en = 1'b1;
      $display("[TB: tb_fpga_top      ] Uploading S19 over UART...");
      wait_upload_done(error_cnt);
      wait_gpo_start(error_cnt);
      wait_gpo_done(error_cnt);
      wait_tx_idle(error_cnt);
    end

    $display("[TB: tb_fpga_top      ]");
    $display("[TB: tb_fpga_top      ] GPO_PORT final = 0x%02h", gpo_port);
    $display("[TB: tb_fpga_top      ] Errors         = %0d", error_cnt);
    $display("[TB: tb_fpga_top      ]");
    $display("[TB: tb_fpga_top      ] ////////////////////////////////////////////////////////////////////");
    $display("[TB: tb_fpga_top      ] //     Turbo9 FPGA Stim Bench End");
    $display("[TB: tb_fpga_top      ] ////////////////////////////////////////////////////////////////////");
    $display("[TB: tb_fpga_top      ]");
    if (error_cnt == 0) begin
      $display("[TB: tb_fpga_top      ] Bench PASS!");
    end else begin
      $display("[TB: tb_fpga_top      ] Bench FAIL!");
    end
    $display("[TB: tb_fpga_top      ]");

    // The agent's console thread samples TB_DONE_I once per two UART clocks,
    // so give it time to reach its $fclose rather than relying on the
    // simulator flushing at exit.
    tb_done = 1'b1;
    wait_clk_cycles(TEARDOWN_CYCLES);
    $finish();

  end

  ///////////////////////////////////////////////////////////////////////////
  // DUT
  ///////////////////////////////////////////////////////////////////////////
  // The LED and 7-segment pins are left open. Tie off every input, an unknown
  // soft reset button never lets the SoC out of reset.
`ifdef TURBO9_TB_BOARD_BASYS_3
  fpga_basys_3 I_fpga_board
  (
    // Inputs: Clock & Reset
    .clk          (clk100       ),
    .btnU         (rst          ), // hard reset
    .btnD         (1'b0         ), // soft reset

    // Inputs
    .btnL         (1'b0         ),
    .btnC         (1'b0         ),
    .btnR         (1'b0         ),
    .sw           (16'h0000     ),
    .RsRx         (uart_agt_txd ), // from agent TXD_PIN_O

    // Outputs
    .RsTx         (uart_dut_txd ), // to   agent RXD_PIN_I
    .led          (             ),
    .seg          (             ),
    .seg_dp       (             ),
    .seg_an       (             )
  );
`else // TURBO9_TB_BOARD_ARTY_A7 (default)
  fpga_arty_a7 I_fpga_board
  (
    // Inputs: Clock & Reset
    .CLK100MHZ    (clk100       ),
    .ck_rst       (~rst         ), // hard reset, active low

    // Inputs
    .sw           (4'h0         ),
    .btn          (4'h0         ), // btn[3] is the soft reset
    .uart_txd_in  (uart_agt_txd ), // from agent TXD_PIN_O

    // Outputs
    .uart_rxd_out (uart_dut_txd ), // to   agent RXD_PIN_I
    .led          (             ),
    .led0_b       (             ),
    .led0_g       (             ),
    .led0_r       (             ),
    .led1_b       (             ),
    .led1_g       (             ),
    .led1_r       (             ),
    .led2_b       (             ),
    .led2_g       (             ),
    .led2_r       (             ),
    .led3_b       (             ),
    .led3_g       (             ),
    .led3_r       (             )
  );
`endif

  ///////////////////////////////////////////////////////////////////////////
  // UART Agent
  ///////////////////////////////////////////////////////////////////////////
  // Note the crossover: the agent's TX drives the DUT's RX pin.
  tb_dv_uart_agent
  #(
    .CONSOLE_FILENAME_LEN (16), // "fpga_console.txt"
    .UPLOAD_FILENAME_LEN  (96)  // s19_file
  )
  I_tb_dv_uart_agent
  (
    // Filenames
    .CONSOLE_FILENAME_I ("fpga_console.txt" ),
    .UPLOAD_FILENAME_I  (s19_file           ),

    // Inputs: Clock & Reset
    .RST_I              (`fpga_uart_rst     ), // Active high
    .CLK_I              (`fpga_uart_clk     ), // UART clock

    // TB Control Inputs
    .CONSOLE_EN_I       (console_en         ),
    .UPLOAD_EN_I        (upload_en          ),
    .TB_DONE_I          (tb_done            ),

    .RXD_PIN_I          (uart_dut_txd       ), // from the board TXD pin
    .CTS_PIN_I          (uart_cts           ), // DUT receiver has room

    .TXD_PIN_O          (uart_agt_txd       ), // to   the board RXD pin
    .UPLOAD_DONE_O      (upload_done        )
  );

  ///////////////////////////////////////////////////////////////////////////
  // Waits
  ///////////////////////////////////////////////////////////////////////////
  // tb_dv_lib.v is included into tb_dv_top's module scope and reaches out for
  // sysclk, seed, model_output_port, `model_error, `tb_mem and `model_mem.
  // None of those exist in this bench, so its waits cannot be reused.
  task wait_clk_cycles(input integer total);
    integer cnt;
  begin
    cnt = 0;
    while (cnt < total) begin
      @(posedge clk100) cnt = cnt + 1;
    end
  end
  endtask

  task wait_upload_done(inout integer error_cnt);
    integer cnt;
  begin
    if (error_cnt == 0) begin // skip once an earlier step failed
      cnt = 0;
      while ((cnt < UART_TIMEOUT) && ~upload_done) begin
        @(posedge clk100) cnt = cnt + 1;
      end
      if (~upload_done) begin
        $display("[TB: tb_fpga_top      ] ERROR S19 upload did not finish. (timeout)");
        error_cnt = error_cnt + 1;
      end else begin
        $display("[TB: tb_fpga_top      ] S19 upload complete. (%0d cycles)", cnt);
      end
    end
  end
  endtask

  task wait_gpo_start(inout integer error_cnt);
    integer cnt;
  begin
    if (error_cnt == 0) begin // skip once an earlier step failed
      cnt = 0;
      while ((cnt < UART_TIMEOUT) && ~gpo_saw_start) begin
        @(posedge clk100) cnt = cnt + 1;
      end
      if (~gpo_saw_start) begin
        $display("[TB: tb_fpga_top      ] ERROR bootloader never called the program (GPO $01). Image rejected?");
        error_cnt = error_cnt + 1;
      end else begin
        $display("[TB: tb_fpga_top      ] Program called. (%0d cycles)", cnt);
      end
    end
  end
  endtask

  task wait_gpo_done(inout integer error_cnt);
    integer cnt;
  begin
    if (error_cnt == 0) begin // skip once an earlier step failed
      cnt = 0;
      while ((cnt < PROG_TIMEOUT) && ~gpo_saw_done) begin
        @(posedge clk100) cnt = cnt + 1;
      end
      if (~gpo_saw_done) begin
        $display("[TB: tb_fpga_top      ] ERROR program never returned (GPO $02). Hung?");
        error_cnt = error_cnt + 1;
      end else begin
        $display("[TB: tb_fpga_top      ] Program returned. (%0d cycles)", cnt);
      end
    end
  end
  endtask

  // putchar_b returns on the store, not on shift-out, so the program's last
  // character is still going out when GPO $02 lands. The first TX idle after
  // that has it out; the boot ROM's banner reprint may or may not follow.
  task wait_tx_idle(inout integer error_cnt);
    integer cnt;
  begin
    if (error_cnt == 0) begin // skip once an earlier step failed
      cnt = 0;
      while ((cnt < UART_TIMEOUT) && !(`fpga_uart_tx_idle)) begin
        @(posedge clk100) cnt = cnt + 1;
      end
      if (!(`fpga_uart_tx_idle)) begin
        $display("[TB: tb_fpga_top      ] ERROR DUT UART TX never went idle.");
        error_cnt = error_cnt + 1;
      end else begin
        $display("[TB: tb_fpga_top      ] DUT UART TX idle. (%0d cycles)", cnt);
      end
    end
  end
  endtask

endmodule
