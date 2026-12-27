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
//              one event per instruction boundary
//
//////////////////////////////////////////////////////////////////////////////
// History:
// 12.27.2026 - Kevin Phillipson
//   File created
//
//////////////////////////////////////////////////////////////////////////////
// [TURBO9_HEADER_END]

/////////////////////////////////////////////////////////////////////////////
//                         Interrupt Agent
/////////////////////////////////////////////////////////////////////////////
// Bit i of each vector is the line value at boundary i (instruction start or
// interrupt dispatch), counted from the boundary where PC == ARM_PC. Each
// side counts its own boundaries, so model/DUT cycle timing does not matter.
//
// Pins change on the negedge of the cycle a boundary commits, so the next
// posedge registers them and the following boundary sees them, even for back
// to back 1-cycle instructions. Boundary 0 is where the agent arms, nothing
// can be driven ahead of it, so bit 0 is always 0. Pins drop to 0 at the
// done routine so neither side is mid-handler at the memory compare.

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

  // Inputs: DUT boundary (microsequencer JTA word committing) and PC
  input             DUT_BOUNDARY_I,
  input      [15:0] DUT_PC_I,

  // Inputs: Model boundary (count changes at each loop top) and PC
  input      [31:0] MODEL_BOUNDARY_CNT_I,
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

  localparam EVENTS = 32;

  ////////////////////////////////////////////////////////////////////////////
  // Control (written by the testcase through irq_agent_load in tb_dv_lib)
  ////////////////////////////////////////////////////////////////////////////
  reg              enable;
  integer          density;     // IRQ/FIRQ percent per boundary (+irq_density)
  integer          nmi_density; // NMI percent per boundary (+nmi_density), low:
                                // NMI is the only one that nests without limit
  reg [EVENTS-1:0] irq_bits;
  reg [EVENTS-1:0] firq_bits;
  reg [EVENTS-1:0] nmi_bits;

  initial begin
    enable      = 1'b0;
    density     = 25;
    nmi_density = 10;
    irq_bits    = {EVENTS{1'b0}};
    firq_bits   = {EVENTS{1'b0}};
    nmi_bits    = {EVENTS{1'b0}};
    if ($value$plusargs("irq_density=%0d", density));
    if ($value$plusargs("nmi_density=%0d", nmi_density));
  end

  ////////////////////////////////////////////////////////////////////////////
  // Per-Side Sequencer State
  ////////////////////////////////////////////////////////////////////////////
  reg        dut_armed;
  reg        dut_stopped;
  integer    dut_idx;

  reg        model_armed;
  reg        model_stopped;
  integer    model_idx;
  reg [31:0] model_cnt_seen;

  ////////////////////////////////////////////////////////////////////////////
  // DUT Driver
  ////////////////////////////////////////////////////////////////////////////
  always @(negedge CLK_I) begin
    if (RST_I) begin
      dut_armed   <= 1'b0;
      dut_stopped <= 1'b0;
      dut_idx     <= 0;
      DUT_IRQ_O   <= 1'b0;
      DUT_FIRQ_O  <= 1'b0;
      DUT_NMI_O   <= 1'b0;
    end else if (enable && DUT_BOUNDARY_I && ~dut_stopped) begin
      if (dut_armed || (DUT_PC_I == ARM_PC)) begin
        dut_armed <= 1'b1;
        if ((DUT_PC_I == DONE_PC_S) || (DUT_PC_I == DONE_PC_U) || (dut_idx == EVENTS-1)) begin
          dut_stopped <= 1'b1;
          DUT_IRQ_O   <= 1'b0;
          DUT_FIRQ_O  <= 1'b0;
          DUT_NMI_O   <= 1'b0;
        end else begin
          dut_idx     <= dut_idx + 1;
          DUT_IRQ_O   <= irq_bits [dut_idx+1];
          DUT_FIRQ_O  <= firq_bits[dut_idx+1];
          DUT_NMI_O   <= nmi_bits [dut_idx+1];
        end
      end
    end
  end

  ////////////////////////////////////////////////////////////////////////////
  // Model Driver
  ////////////////////////////////////////////////////////////////////////////
  // The model loop top runs just after a posedge and every model instruction
  // is at least 2 clocks, so at most one new boundary per negedge.
  always @(negedge CLK_I) begin
    if (RST_I) begin
      model_armed    <= 1'b0;
      model_stopped  <= 1'b0;
      model_idx      <= 0;
      model_cnt_seen <= 32'd0;
      MODEL_IRQ_O    <= 1'b0;
      MODEL_FIRQ_O   <= 1'b0;
      MODEL_NMI_O    <= 1'b0;
    end else if (MODEL_BOUNDARY_CNT_I != model_cnt_seen) begin
      model_cnt_seen <= MODEL_BOUNDARY_CNT_I;
      if (enable && ~model_stopped && (model_armed || (MODEL_PC_I == ARM_PC))) begin
        model_armed <= 1'b1;
        if ((MODEL_PC_I == DONE_PC_S) || (MODEL_PC_I == DONE_PC_U) || (model_idx == EVENTS-1)) begin
          model_stopped <= 1'b1;
          MODEL_IRQ_O   <= 1'b0;
          MODEL_FIRQ_O  <= 1'b0;
          MODEL_NMI_O   <= 1'b0;
        end else begin
          model_idx     <= model_idx + 1;
          MODEL_IRQ_O   <= irq_bits [model_idx+1];
          MODEL_FIRQ_O  <= firq_bits[model_idx+1];
          MODEL_NMI_O   <= nmi_bits [model_idx+1];
        end
      end
    end
  end

endmodule
