// SPDX-FileCopyrightText: 2026 Stone Arch Silicon contributors
// SPDX-License-Identifier: Apache-2.0
// Additional randomized coverage. The directed lesson test remains alu_top_tb.
`timescale 1ns/1ps
module alu_top_random_tb;
  localparam CYCLES = 20000;
  reg clk = 0, rst_n = 0;
  reg [7:0] a = 0, b = 0;
  reg [2:0] op = 0;
  wire [7:0] y;
  wire carry, overflow, zero, negative;
  reg [11:0] pending;
  reg valid = 0;
  integer cycle, checked = 0, errors = 0;
  integer seed = 32'h101a1;

  alu_top dut (.clk(clk), .rst_n(rst_n), .a(a), .b(b), .op(op),
    .y(y), .carry(carry), .overflow(overflow), .zero(zero), .negative(negative));
  always #5 clk = ~clk;

  // Integer arithmetic is independent of the DUT's gate-level carry equations.
  function [11:0] model(input [7:0] ma, input [7:0] mb, input [2:0] mop);
    integer ua, ub, sa, sb, total;
    reg [7:0] r;
    reg c, v;
    begin
      ua = ma; ub = mb;
      sa = ma[7] ? ua - 256 : ua;
      sb = mb[7] ? ub - 256 : ub;
      c = 0; v = 0; total = 0;
      case (mop)
        0: begin
          r = ua + ub; c = (ua + ub > 255); total = sa + sb;
          v = (total < -128 || total > 127);
        end
        1: begin
          r = ua - ub; c = (ua >= ub); total = sa - sb;
          v = (total < -128 || total > 127);
        end
        2: r = ma & mb;
        3: r = ma | mb;
        4: r = ma ^ mb;
        5: r = ~ma;
        6: r = ma << 1;
        7: r = ma >> 1;
      endcase
      model = {r, c, v, (r == 0), r[7]};
    end
  endfunction

  task check(input [11:0] expected);
    begin
      if ({y, carry, overflow, zero, negative} !== expected) begin
        if (errors < 10) $display("FAIL cycle %0d: got %h expected %h",
          cycle, {y, carry, overflow, zero, negative}, expected);
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    repeat (2) @(posedge clk);
    #1; check(12'h002); // All reset outputs, including all four flags.
    for (cycle = 0; cycle < CYCLES; cycle = cycle + 1) begin
      @(negedge clk);
      rst_n = 1;
      a = $random(seed); b = $random(seed);
      op = (cycle < 8) ? cycle[2:0] : $random(seed);
      @(posedge clk); #1;
      if (valid) begin check(pending); checked = checked + 1; end
      else check(12'h002); // First release edge returns the reset bubble.
      pending = model(a, b, op);
      valid = 1;
    end
    // Drain the final accepted input: sampled at edge N, output at edge N+1.
    @(negedge clk); a = 0; b = 0; op = 0;
    @(posedge clk); #1; check(pending); checked = checked + 1;
    if (checked != CYCLES) errors = errors + 1;
    if (errors == 0) begin
      $display("PASS: %0d randomized wrapper results checked.", checked);
      $display("VULKOS_RESULT: PASS");
    end else begin
      $display("VULKOS_RESULT: FAIL");
      $fatal(1, "%0d wrapper errors", errors);
    end
    $finish;
  end
  initial begin
    #(CYCLES * 10 + 1000);
    $display("VULKOS_RESULT: FAIL");
    $fatal(1, "Wrapper test timed out");
  end
endmodule
