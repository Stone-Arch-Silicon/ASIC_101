# Page 9 — Verify the ALU properly

## What you are learning

Verification is not “look at a waveform and decide it seems okay.”

A good beginner project should tell you automatically when it is wrong.

On this page you will:

- exhaustively verify every combinational ALU input
- keep the exhaustive test separate from waveform generation
- create a small directed waveform test
- learn a repeatable debugging process

## 1. How many ALU input combinations exist?

The ALU core has:

```text
256 possible values of a
256 possible values of b
8 possible values of op
```

Therefore:

```text
256 × 256 × 8 = 524,288
```

input combinations.

That is small enough to simulate exhaustively.

For a large processor, exhaustive simulation would be impossible.

For this tiny ALU, it is practical. Exhaustive here means all known 0/1 values at the combinational interface. It does not cover x/z propagation, physical timing, metastability, or the registered wrapper, which has a separate test below.

## 2. Create the exhaustive testbench

Create:

```text
tb/alu_tb.v
```

with:

```verilog
`timescale 1ns/1ps

module alu_tb;

  reg  [7:0] a;
  reg  [7:0] b;
  reg  [2:0] op;

  wire [7:0] y;
  wire       carry;
  wire       overflow;
  wire       zero;
  wire       negative;

  reg  [7:0] exp_y;
  reg        exp_carry;
  reg        exp_overflow;
  reg        exp_zero;
  reg        exp_negative;
  reg  [8:0] tmp;

  integer ia;
  integer ib;
  integer iop;
  integer errors;
  integer signed_a, signed_b, signed_result;

  alu_core dut (
    .a        (a),
    .b        (b),
    .op       (op),
    .y        (y),
    .carry    (carry),
    .overflow (overflow),
    .zero     (zero),
    .negative (negative)
  );

  task check_current;
    begin

      exp_y        = 8'h00;
      exp_carry    = 1'b0;
      exp_overflow = 1'b0;
      tmp          = 9'h000;

      signed_a = (a < 128) ? a : a - 256;
      signed_b = (b < 128) ? b : b - 256;
      signed_result = 0;

      case (op)

        3'b000: begin
          tmp          = {1'b0, a} + {1'b0, b};
          exp_y        = tmp[7:0];
          exp_carry    = tmp[8];
          signed_result = signed_a + signed_b;
          exp_overflow = (signed_result < -128 || signed_result > 127);
        end

        3'b001: begin
          tmp          = {1'b0, a} - {1'b0, b};
          exp_y        = tmp[7:0];
          exp_carry    = (a >= b);
          signed_result = signed_a - signed_b;
          exp_overflow = (signed_result < -128 || signed_result > 127);
        end

        3'b010: exp_y = a & b;
        3'b011: exp_y = a | b;
        3'b100: exp_y = a ^ b;
        3'b101: exp_y = ~a;
        3'b110: exp_y = a << 1;
        3'b111: exp_y = a >> 1;

      endcase

      exp_zero     = (exp_y == 8'h00);
      exp_negative = exp_y[7];

      #1;

      if (
        y        !== exp_y        ||
        carry    !== exp_carry    ||
        overflow !== exp_overflow ||
        zero     !== exp_zero     ||
        negative !== exp_negative
      ) begin

        if (errors < 20) begin
          $display(
            "FAIL op=%b a=%h b=%h | y=%h c=%b v=%b z=%b n=%b | expected y=%h c=%b v=%b z=%b n=%b",
            op, a, b,
            y, carry, overflow, zero, negative,
            exp_y, exp_carry, exp_overflow, exp_zero, exp_negative
          );
        end

        errors = errors + 1;

      end
    end
  endtask

  initial begin

    errors = 0;
    a      = 8'h00;
    b      = 8'h00;
    op     = 3'b000;

    for (iop = 0; iop < 8; iop = iop + 1) begin
      for (ia = 0; ia < 256; ia = ia + 1) begin
        for (ib = 0; ib < 256; ib = ib + 1) begin

          op = iop[2:0];
          a  = ia[7:0];
          b  = ib[7:0];

          check_current;

        end
      end
    end

    if (errors == 0) begin
      $display("PASS: all 524288 exhaustive ALU vectors passed.");
      $display("VULKOS_RESULT: PASS");
    end else begin
      $display("VULKOS_RESULT: FAIL");
      $fatal(1, "%0d vectors failed", errors);
    end

    $finish;
  end

endmodule
```

## 3. Why the testbench may use `+`

The design rule says:

> `adder8` must explicitly implement the adder structure.

The testbench is different.

Its job is to calculate an independent expected answer.

Using:

```verilog
+
```

inside the testbench is appropriate because it gives us a simple reference model to compare against the custom hardware. Signed operands are converted to integers and overflow is checked against -128 through 127, independently of the RTL sign-bit equations. SUB carry uses the unsigned a ≥ b definition. This reduces the chance that the testbench repeats the same implementation mistake.

## 4. Run the exhaustive test

Keep only `alu_tb` as a testbench for Icarus, or select it in **Tools → Verilator → Simulate**. The design files are `src/adder8.v` and `src/alu_core.v`. Check, then Simulate, and read the full result log.

Expect `PASS: all 524288 exhaustive ALU vectors passed.` followed by `VULKOS_RESULT: PASS`. A timeout or Completed without this summary is not a pass. Keep the first failing vector and final error count; fix known failures before physical implementation.

## 5. Do not dump every exhaustive vector to a waveform

A common beginner mistake is to create a VCD for a huge test.

That can create unnecessarily large waveform files.

Instead:

```text
exhaustive test → automatic PASS/FAIL
small directed test → waveform
```

Use each tool for what it does best.

## 6. Create a directed waveform testbench

Create `tb/alu_wave_tb.v`. Use only this testbench for Icarus, or select `alu_wave_tb` in Verilator. This short test now checks its answers as well as producing a waveform.

```verilog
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
```

Choose **Simulate**, expect six passing cases and the marker, then **Inspect → Open waves**. Expand `alu_wave_tb` and add a, b, op, y, carry, overflow, zero, negative. Use hexadecimal radix for eight-bit data and binary for op/flags.

| Interval (ns) | Operation | y (hex) | carry | overflow | zero | negative |
| --- | --- | --- | --- | --- | --- | --- |
| 0–10 | 01 + 01 | 02 | 0 | 0 | 0 | 0 |
| 10–20 | 7F + 01 | 80 | 0 | 1 | 0 | 1 |
| 20–30 | 00 - 01 | FF | 0 | 0 | 0 | 1 |
| 30–40 | AA XOR 55 | FF | 0 | 0 | 0 | 1 |
| 40–50 | 81 shifted left | 02 | 0 | 0 | 0 | 0 |
| 50–60 | 81 shifted right | 40 | 0 | 0 | 0 | 0 |

The twelve-bit expected literal packs the eight-bit result followed by four flag bits. For example 805 hex means y=80 and flags 0101 (carry=0, overflow=1, zero=0, negative=1). Save the waveform screenshot outside Inputs, or record NOT EXPOSED and use this table with the passing log.

## 6B. Verify the registered wrapper

Create `tb/alu_top_tb.v` with the code below and select it explicitly, or use a separate blank project containing the three design files and this single testbench. Core verification does not test these registers.

```verilog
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
```

Expect **37 checks** and `VULKOS_RESULT: PASS`. This checks every output on reset, output stability between edges, input capture at N and output at N+1, consecutive transactions, all eight opcodes, signed overflow, carry/no-borrow, a reset during pending work, the first post-reset bubble, the last transaction draining, and a reset pulse that misses all rising edges.

In the native viewer, inspect `alu_top_tb.dut` for a_q, b_q, op_q, y_comb and registered y. If optimized internal signals are absent under Verilator, use Icarus with this testbench alone. The expected behavior is the Page 8 edge table; no private viewer signal is required to establish the self-checking result.

## 7. Debugging procedure

When a test fails, do not randomly edit code.

Use this sequence.

### Step A — read the first failing vector

Example:

```text
FAIL op=001 a=00 b=01 ...
```

That already tells you which operation and operands triggered the bug.

### Step B — reproduce only that case

Put the failing input into the directed waveform test.

### Step C — inspect intermediate signals

Open the DUT hierarchy and inspect signals such as:

```text
sub
b_arith
arithmetic_result
arithmetic_cout
```

### Step D — trace backward

Ask:

```text
Where is the first signal that becomes wrong?
```

That is usually more useful than staring only at the final output.

### Step E — fix one thing and rerun the full test

After fixing the directed case, rerun all:

```text
524,288
```

vectors.

A local fix is not enough if it breaks another case.

## 8. Common beginner bugs

### Wrong width

Example:

```verilog
reg [7:0] tmp;
```

cannot hold a 9-bit carry-out.

Use:

```verilog
reg [8:0] tmp;
```

when checking 8-bit addition plus carry.

### Signedness assumptions

A bit pattern has no inherent human meaning unless you know how the logic interprets it.

For example:

```text
11111111
```

may be:

```text
255 unsigned
```

or:

```text
-1 signed two's complement
```

### Latches

If a combinational `always @*` block does not assign every output on every path, synthesis may infer storage.

### Confusing carry with overflow

They describe different arithmetic conditions.

### Huge waveforms

Do not dump every signal for every exhaustive vector unless you have a specific reason.

## 9. Save your verified revision

Preserve exact RTL and each testbench, the four test summaries (adder, core, directed, wrapper), waveforms/screenshots when available, and a manifest linking them to the source snapshot and date. Download files individually if the platform offers no complete archive.

Git is an optional way to version this snapshot; it is not a command to type into Vulkos Terminal. A source change invalidates the old verification claim until the relevant tests run again.

## Before continuing

You are ready for synthesis when:

- [ ] the adder exhaustive test passes
- [ ] all 524,288 ALU combinations pass
- [ ] you inspected the directed ALU waveform
- [ ] you understand how to reproduce a failing vector
- [ ] the wrapper passes all 37 reset/latency/flag checks
- [ ] the exact verified inputs and result logs are saved together
