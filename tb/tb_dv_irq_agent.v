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
// Description: Interrupt agent: drives IRQ/FIRQ/NMI on the DUT and the model
//              one event per instruction boundary or wait start
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 12.27.2026 - Kevin Phillipson
//   File created
// 12.29.2026 - Kevin Phillipson
//   Wait start events, 1-clock pulses, wake watchdog
//   64 events per vector
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                         Interrupt Agent
/////////////////////////////////////////////////////////////////////////////
// Bit i of each vector is the line value at event i, counted from the
// boundary where PC == ARM_PC. An event is a boundary (instruction start or
// interrupt dispatch) or a CWAI/SYNC wait start. Each side counts its own
// events, so model/DUT cycle timing does not matter.
//
// Pins change on the negedge of the cycle an event commits, so the next
// posedge registers them and the following boundary sees them, even for back
// to back 1-cycle instructions. Event 0 is where the agent arms, nothing
// can be driven ahead of it, so bit 0 is always 0. Pins drop to 0 at the
// done routine so neither side is mid-handler at the memory compare.
//
// A pulse bit makes the line high for pulse_clks (1 or 2) clocks instead of
// held: 1 clock releases a SYNC without service, 2 clocks get serviced. IRQ/FIRQ are
// not latched and the model is not cycle exact, so their pulses only fire
// where both sides agree on the outcome: wait starts, and boundaries on an
// instruction 3+ clocks long on both sides (inc_mask, the testcase's
// INC [>ptr]). Elsewhere the level bit is used. NMI is latched and pulses
// anywhere.
//
// Wake watchdog: WDOG_CLKS clocks into a wait, NMI gets an edge (low, then
// high), so a CWAI with everything masked or a SYNC with no line can't hang.

module tb_dv_irq_agent
#(
  parameter [15:0] ARM_PC    = 16'h0000, // code_under_test
  parameter [15:0] DONE_PC_S = 16'h0000, // done_s_ptr
  parameter [15:0] DONE_PC_U = 16'h0000  // done_u_ptr
)
(
  // Inputs: Clock & Reset
  input             CLK_I,
  input             RST_I,

  // Inputs: DUT boundary (microsequencer JTA word committing), wait, PC
  input             DUT_BOUNDARY_I,
  input             DUT_WAIT_I,
  input      [15:0] DUT_PC_I,

  // Inputs: Model boundary (count changes at each loop top), wait, PC
  input      [31:0] MODEL_BOUNDARY_CNT_I,
  input             MODEL_WAIT_I,
  input      [15:0] MODEL_PC_I,

  // Outputs: DUT interrupt pins
  output reg        DUT_IRQ_O,
  output reg        DUT_FIRQ_O,
  output reg        DUT_NMI_O,

  // Outputs: Model interrupt pins
  output reg        MODEL_IRQ_O,
  output reg        MODEL_FIRQ_O,
  output reg        MODEL_NMI_O
);

  localparam EVENTS    = 64;
  localparam WDOG_CLKS = 16;

  ////////////////////////////////////////////////////////////////////////////
  // Control (written by the testcase through the irq_agent_* tasks below)
  ////////////////////////////////////////////////////////////////////////////
  reg              enable;
  integer          density;     // IRQ/FIRQ percent per event (+irq_density)
  integer          nmi_density; // NMI percent per event (+nmi_density), low:
                                // NMI is the only one that nests without limit
  reg [EVENTS-1:0] irq_bits;
  reg [EVENTS-1:0] firq_bits;
  reg [EVENTS-1:0] nmi_bits;
  reg [EVENTS-1:0] irq_pulse_bits;
  reg [EVENTS-1:0] firq_pulse_bits;
  reg [EVENTS-1:0] nmi_pulse_bits;
  integer          pulse_clks;  // pulse width, 1 or 2
  reg       [63:0] inc_mask;    // bit k = long instruction at ARM_PC+k

  initial begin
    enable          = 1'b0;
    density         = 25;
    nmi_density     = 5;
    irq_bits        = {EVENTS{1'b0}};
    firq_bits       = {EVENTS{1'b0}};
    nmi_bits        = {EVENTS{1'b0}};
    irq_pulse_bits  = {EVENTS{1'b0}};
    firq_pulse_bits = {EVENTS{1'b0}};
    nmi_pulse_bits  = {EVENTS{1'b0}};
    pulse_clks      = 1;
    inc_mask        = 64'h0;
    if ($value$plusargs("irq_density=%0d", density));
    if ($value$plusargs("nmi_density=%0d", nmi_density));
  end

  ////////////////////////////////////////////////////////////////////////////
  // Load the Interrupt Agent
  ////////////////////////////////////////////////////////////////////////////
  // Random vectors (IRQ/FIRQ at irq_density, NMI at nmi_density percent per
  // boundary), or fixed ones from +irq_vec/+firq_vec/+nmi_vec (hex) for
  // directed debug. Bit 0 is always 0 (the agent arms on boundary 0).
  task irq_agent_load(input en, inout integer seed);
    reg [EVENTS-1:0] vec [0:2];
    reg [EVENTS-1:0] plusarg_vec;
    integer    line;
    integer    bit_idx;
  begin
    for (line = 0; line < 3; line++) begin
      for (bit_idx = 0; bit_idx < EVENTS; bit_idx++) begin
        vec[line][bit_idx] = (({$random(seed)} % 100) < ((line == 2) ? nmi_density : density));
      end
    end
    if ($value$plusargs("irq_vec=%h",  plusarg_vec)) vec[0] = plusarg_vec;
    if ($value$plusargs("firq_vec=%h", plusarg_vec)) vec[1] = plusarg_vec;
    if ($value$plusargs("nmi_vec=%h",  plusarg_vec)) vec[2] = plusarg_vec;
    enable    = en;
    irq_bits  = vec[0] & ~1;
    firq_bits = vec[1] & ~1;
    nmi_bits  = vec[2] & ~1;
    irq_agent_pulse_clear;
    $display("[TB: irq_agent_load ] enable=%b IRQ=0x%16x FIRQ=0x%16x NMI=0x%16x",
             enable, irq_bits, firq_bits, nmi_bits);
  end
  endtask

  ////////////////////////////////////////////////////////////////////////////
  // Load the Interrupt Agent Pulse Vectors (random, call after a load/set)
  ////////////////////////////////////////////////////////////////////////////
  // No pulse where the next event drives the line high: DUT events can be
  // back to back, which merges the two highs into one, the model's can't.
  // inc_mask bit k = an instruction 3+ clocks long on both sides at
  // code_under_test+k, where IRQ/FIRQ pulses may also fire.
  task irq_agent_pulse_load(input [63:0] inc_mask_in, inout integer seed);
    reg [EVENTS-1:0] vec   [0:2];
    reg [EVENTS-1:0] level [0:2];
    integer    line;
    integer    bit_idx;
  begin
    level[0] = irq_bits;
    level[1] = firq_bits;
    level[2] = nmi_bits;
    for (line = 0; line < 3; line++) begin
      for (bit_idx = 0; bit_idx < EVENTS; bit_idx++) begin
        vec[line][bit_idx] = (({$random(seed)} % 100) < ((line == 2) ? nmi_density : density));
      end
      vec[line] = vec[line] & ~1 & ~((level[line] | vec[line]) >> 1);
    end
    irq_pulse_bits  = vec[0];
    firq_pulse_bits = vec[1];
    nmi_pulse_bits  = vec[2];
    pulse_clks      = 1 + ({$random(seed)} % 2);
    inc_mask        = inc_mask_in;
    $display("[TB: irq_agent_pulse] IRQ=0x%16x FIRQ=0x%16x NMI=0x%16x width=%0d INC=0x%16x",
             irq_pulse_bits, firq_pulse_bits, nmi_pulse_bits, pulse_clks, inc_mask);
  end
  endtask

  ////////////////////////////////////////////////////////////////////////////
  // Clear the Interrupt Agent Pulse Vectors (levels only)
  ////////////////////////////////////////////////////////////////////////////
  task irq_agent_pulse_clear;
  begin
    irq_pulse_bits  = {EVENTS{1'b0}};
    firq_pulse_bits = {EVENTS{1'b0}};
    nmi_pulse_bits  = {EVENTS{1'b0}};
    pulse_clks      = 1;
    inc_mask        = 64'h0;
  end
  endtask

  ////////////////////////////////////////////////////////////////////////////
  // Set the Interrupt Agent (directed vectors)
  ////////////////////////////////////////////////////////////////////////////
  task irq_agent_set(input en, input [EVENTS-1:0] irq, input [EVENTS-1:0] firq, input [EVENTS-1:0] nmi);
  begin
    enable    = en;
    irq_bits  = irq  & ~1;
    firq_bits = firq & ~1;
    nmi_bits  = nmi  & ~1;
    irq_agent_pulse_clear;
    $display("[TB: irq_agent_set  ] enable=%b IRQ=0x%16x FIRQ=0x%16x NMI=0x%16x",
             enable, irq_bits, firq_bits, nmi_bits);
  end
  endtask

  ////////////////////////////////////////////////////////////////////////////
  // DUT Driver
  ////////////////////////////////////////////////////////////////////////////
  reg         dut_armed;
  reg         dut_stopped;
  integer     dut_idx;
  reg         dut_wait_dly;
  integer     dut_wait_clks;
  integer     dut_pulse_cnt;
  reg   [2:0] dut_pulse;     // {NMI, FIRQ, IRQ} drop when pulse_cnt is 0

  wire        dut_wait_rise = DUT_WAIT_I & ~dut_wait_dly;
  wire        dut_event     = DUT_BOUNDARY_I | dut_wait_rise;
  wire [15:0] dut_pc_ofs    = DUT_PC_I - ARM_PC;
  wire        dut_pulse_ok  = dut_wait_rise | // IRQ/FIRQ pulses
                              (DUT_BOUNDARY_I & (dut_pc_ofs < 16'd64) & inc_mask[dut_pc_ofs[5:0]]);
  wire  [5:0] dut_nxt       = dut_idx + 1;

  always @(negedge CLK_I) begin
    if (RST_I) begin
      dut_armed     <= 1'b0;
      dut_stopped   <= 1'b0;
      dut_idx       <= 0;
      dut_wait_dly  <= 1'b0;
      dut_wait_clks <= 0;
      dut_pulse     <= 3'b000;
      dut_pulse_cnt <= 0;
      DUT_IRQ_O     <= 1'b0;
      DUT_FIRQ_O    <= 1'b0;
      DUT_NMI_O     <= 1'b0;
    end else begin
      dut_wait_dly  <= DUT_WAIT_I;
      dut_wait_clks <= DUT_WAIT_I ? dut_wait_clks + 1 : 0;
      //
      if (enable && dut_event && ~dut_stopped && (dut_armed || (DUT_PC_I == ARM_PC))) begin
        dut_armed <= 1'b1;
        if ((DUT_PC_I == DONE_PC_S) || (DUT_PC_I == DONE_PC_U) || (dut_idx == EVENTS-1)) begin
          dut_stopped <= 1'b1;
          dut_pulse   <= 3'b000;
          DUT_IRQ_O   <= 1'b0;
          DUT_FIRQ_O  <= 1'b0;
          DUT_NMI_O   <= 1'b0;
        end else begin
          dut_idx       <= dut_idx + 1;
          dut_pulse_cnt <= pulse_clks - 1;
          dut_pulse     <= {nmi_pulse_bits[dut_nxt],
                            firq_pulse_bits[dut_nxt] & dut_pulse_ok,
                            irq_pulse_bits [dut_nxt] & dut_pulse_ok} &
                           ~{nmi_bits[dut_nxt], firq_bits[dut_nxt], irq_bits[dut_nxt]};
          DUT_IRQ_O     <= irq_bits [dut_nxt] | (irq_pulse_bits [dut_nxt] & dut_pulse_ok);
          DUT_FIRQ_O    <= firq_bits[dut_nxt] | (firq_pulse_bits[dut_nxt] & dut_pulse_ok);
          DUT_NMI_O     <= nmi_bits [dut_nxt] |  nmi_pulse_bits [dut_nxt];
        end
      end else begin
        if (dut_pulse_cnt != 0) begin
          dut_pulse_cnt <= dut_pulse_cnt - 1;
        end else begin
          dut_pulse <= 3'b000;
          if (dut_pulse[0]) DUT_IRQ_O  <= 1'b0;
          if (dut_pulse[1]) DUT_FIRQ_O <= 1'b0;
          if (dut_pulse[2]) DUT_NMI_O  <= 1'b0;
        end
        if (enable && DUT_WAIT_I && (dut_wait_clks == WDOG_CLKS  )) DUT_NMI_O <= 1'b0;
        if (enable && DUT_WAIT_I && (dut_wait_clks == WDOG_CLKS+1)) DUT_NMI_O <= 1'b1;
      end
    end
  end

  ////////////////////////////////////////////////////////////////////////////
  // Model Driver
  ////////////////////////////////////////////////////////////////////////////
  // The model loop top runs just after a posedge and every model instruction
  // is at least 2 clocks, so at most one new event per negedge.
  reg         model_armed;
  reg         model_stopped;
  integer     model_idx;
  reg  [31:0] model_cnt_seen;
  reg         model_wait_dly;
  integer     model_wait_clks;
  integer     model_pulse_cnt;
  reg   [2:0] model_pulse;   // {NMI, FIRQ, IRQ} drop when pulse_cnt is 0

  wire        model_boundary  = (MODEL_BOUNDARY_CNT_I != model_cnt_seen);
  wire        model_wait_rise = MODEL_WAIT_I & ~model_wait_dly;
  wire        model_event     = model_boundary | model_wait_rise;
  wire [15:0] model_pc_ofs    = MODEL_PC_I - ARM_PC;
  wire        model_pulse_ok  = model_wait_rise | // IRQ/FIRQ pulses
                                (model_boundary & (model_pc_ofs < 16'd64) & inc_mask[model_pc_ofs[5:0]]);
  wire  [5:0] model_nxt       = model_idx + 1;

  always @(negedge CLK_I) begin
    if (RST_I) begin
      model_armed     <= 1'b0;
      model_stopped   <= 1'b0;
      model_idx       <= 0;
      model_cnt_seen  <= 32'd0;
      model_wait_dly  <= 1'b0;
      model_wait_clks <= 0;
      model_pulse     <= 3'b000;
      model_pulse_cnt <= 0;
      MODEL_IRQ_O     <= 1'b0;
      MODEL_FIRQ_O    <= 1'b0;
      MODEL_NMI_O     <= 1'b0;
    end else begin
      model_cnt_seen  <= MODEL_BOUNDARY_CNT_I;
      model_wait_dly  <= MODEL_WAIT_I;
      model_wait_clks <= MODEL_WAIT_I ? model_wait_clks + 1 : 0;
      //
      if (enable && model_event && ~model_stopped && (model_armed || (MODEL_PC_I == ARM_PC))) begin
        model_armed <= 1'b1;
        if ((MODEL_PC_I == DONE_PC_S) || (MODEL_PC_I == DONE_PC_U) || (model_idx == EVENTS-1)) begin
          model_stopped <= 1'b1;
          model_pulse   <= 3'b000;
          MODEL_IRQ_O   <= 1'b0;
          MODEL_FIRQ_O  <= 1'b0;
          MODEL_NMI_O   <= 1'b0;
        end else begin
          model_idx       <= model_idx + 1;
          model_pulse_cnt <= pulse_clks - 1;
          model_pulse     <= {nmi_pulse_bits[model_nxt],
                              firq_pulse_bits[model_nxt] & model_pulse_ok,
                              irq_pulse_bits [model_nxt] & model_pulse_ok} &
                             ~{nmi_bits[model_nxt], firq_bits[model_nxt], irq_bits[model_nxt]};
          MODEL_IRQ_O     <= irq_bits [model_nxt] | (irq_pulse_bits [model_nxt] & model_pulse_ok);
          MODEL_FIRQ_O    <= firq_bits[model_nxt] | (firq_pulse_bits[model_nxt] & model_pulse_ok);
          MODEL_NMI_O     <= nmi_bits [model_nxt] |  nmi_pulse_bits [model_nxt];
        end
      end else begin
        if (model_pulse_cnt != 0) begin
          model_pulse_cnt <= model_pulse_cnt - 1;
        end else begin
          model_pulse <= 3'b000;
          if (model_pulse[0]) MODEL_IRQ_O  <= 1'b0;
          if (model_pulse[1]) MODEL_FIRQ_O <= 1'b0;
          if (model_pulse[2]) MODEL_NMI_O  <= 1'b0;
        end
        if (enable && MODEL_WAIT_I && (model_wait_clks == WDOG_CLKS  )) MODEL_NMI_O <= 1'b0;
        if (enable && MODEL_WAIT_I && (model_wait_clks == WDOG_CLKS+1)) MODEL_NMI_O <= 1'b1;
      end
    end
  end

endmodule
