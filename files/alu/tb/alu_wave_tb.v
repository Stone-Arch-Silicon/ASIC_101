// SPDX-FileCopyrightText: 2026 Stone Arch Silicon contributors
// SPDX-License-Identifier: Apache-2.0

`timescale 1ns/1ps

module alu_wave_tb;
  reg [7:0] a, b;
  reg [2:0] op;
  wire [7:0] y;
  wire carry, overflow, zero, negative;
  integer errors = 0;

  alu_core dut (.a(a), .b(b), .op(op), .y(y), .carry(carry),
    .overflow(overflow), .zero(zero), .negative(negative));

  // expected packs {y, carry, overflow, zero, negative} into 12 bits.
  task check;
    input [7:0] ta, tb;
    input [2:0] operation;
    input [11:0] expected;
    begin
      a = ta; b = tb; op = operation;
      #10;
      if ({y, carry, overflow, zero, negative} !== expected) begin
        errors = errors + 1;
        $display("FAIL op=%b a=%h b=%h got=%h expected=%h",
          op, a, b, {y, carry, overflow, zero, negative}, expected);
      end
    end
  endtask

  initial begin
    $dumpfile("alu_wave.vcd");
    $dumpvars(0, alu_wave_tb);
    check(8'h01, 8'h01, 3'b000, 12'h020);
    check(8'h7F, 8'h01, 3'b000, 12'h805);
    check(8'h00, 8'h01, 3'b001, 12'hFF1);
    check(8'hAA, 8'h55, 3'b100, 12'hFF1);
    check(8'h81, 8'h00, 3'b110, 12'h020);
    check(8'h81, 8'h00, 3'b111, 12'h400);
    if (errors == 0) begin
      $display("PASS: all 6 directed ALU cases passed.");
      $display("VULKOS_RESULT: PASS");
    end else begin
      $display("VULKOS_RESULT: FAIL");
      $fatal(1, "%0d directed cases failed", errors);
    end
    $finish;
  end
endmodule
