// SPDX-FileCopyrightText: 2026 Stone Arch Silicon contributors
// SPDX-License-Identifier: Apache-2.0

`timescale 1ns/1ps

module alu_top_tb;
  reg clk = 0;
  reg rst_n = 0;
  reg [7:0] a = 0, b = 0;
  reg [2:0] op = 0;
  wire [7:0] y;
  wire carry, overflow, zero, negative;
  reg [11:0] pending = 12'h002;
  reg [11:0] held;
  integer checks = 0;
  integer errors = 0;

  alu_top dut (.clk(clk), .rst_n(rst_n), .a(a), .b(b), .op(op),
    .y(y), .carry(carry), .overflow(overflow), .zero(zero),
    .negative(negative));
  always #5 clk = ~clk;

  task check;
    input [11:0] expected;
    begin
      checks = checks + 1;
      if ({y, carry, overflow, zero, negative} !== expected) begin
        errors = errors + 1;
        $display("FAIL check=%0d got=%h expected=%h", checks,
          {y, carry, overflow, zero, negative}, expected);
      end
    end
  endtask

  // Drive away from capture edges; check both stability and pipeline result.
  task step;
    input reset_n;
    input [7:0] next_a, next_b;
    input [2:0] next_op;
    input [11:0] next_result;
    begin
      @(negedge clk);
      held = {y, carry, overflow, zero, negative};
      rst_n = reset_n; a = next_a; b = next_b; op = next_op;
      #1; check(held);
      @(posedge clk);
      #1;
      if (!reset_n) begin
        check(12'h002);
        pending = 12'h002;
      end else begin
        check(pending);
        pending = next_result;
      end
    end
  endtask

  initial begin
    $dumpfile("alu_top.vcd");
    $dumpvars(0, alu_top_tb);
    @(posedge clk); #1; check(12'h002);
    step(0, 8'hFF, 8'h01, 3'b000, 12'h00A);
    step(1, 8'h01, 8'h01, 3'b000, 12'h020);
    step(1, 8'h7F, 8'h01, 3'b000, 12'h805);
    step(1, 8'h00, 8'h01, 3'b001, 12'hFF1);
    step(1, 8'h05, 8'h03, 3'b001, 12'h028);
    step(1, 8'h80, 8'h01, 3'b001, 12'h7FC);
    step(1, 8'hAA, 8'h55, 3'b010, 12'h002);
    step(1, 8'hAA, 8'h55, 3'b011, 12'hFF1);
    step(1, 8'hAA, 8'h55, 3'b100, 12'hFF1);
    step(1, 8'hFF, 8'h00, 3'b101, 12'h002);
    step(1, 8'h81, 8'h00, 3'b110, 12'h020);
    step(1, 8'h81, 8'h00, 3'b111, 12'h400);
    step(1, 8'hFF, 8'h01, 3'b000, 12'h00A);
    step(1, 8'h7F, 8'h01, 3'b000, 12'h805);
    // Reset discards the pending overflowing transaction.
    step(0, 8'hFF, 8'hFF, 3'b011, 12'hFF1);
    step(1, 8'h05, 8'h03, 3'b001, 12'h028);
    // Drain the last real transaction before finishing.
    step(1, 8'h00, 8'h00, 3'b000, 12'h002);
    held = {y, carry, overflow, zero, negative};
    #1; rst_n = 0;
    #1; check(held); rst_n = 1;
    @(posedge clk); #1; check(12'h002);
    if (checks != 37) errors = errors + 1;
    if (errors == 0) begin
      $display("PASS: alu_top passed %0d reset/latency/flag checks.", checks);
      $display("VULKOS_RESULT: PASS");
    end else begin
      $display("VULKOS_RESULT: FAIL");
      $fatal(1, "%0d wrapper checks failed", errors);
    end
    $finish;
  end

  initial begin
    #1000;
    $display("VULKOS_RESULT: FAIL");
    $fatal(1, "Wrapper test timed out");
  end
endmodule
