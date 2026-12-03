# Page 6 — Registers, clocks, and sequential logic

## What you are learning

So far, everything has been combinational.

Now you will build hardware that remembers a value.

You will learn:

- clocks
- rising edges
- registers
- synchronous reset
- nonblocking assignment
- latency
- the basic idea behind register-to-register timing

## 1. What is a register?

A register stores bits.

An 8-bit register stores one 8-bit value.

A common synchronous design rule is:

```text
capture new state on a clock edge
```

Between clock edges, the register keeps its previous value.

## 2. What is a clock?

A clock is a periodic signal.

Conceptually:

```text
0 1 0 1 0 1 0 1 ...
```

A **rising edge** is a transition from:

```text
0 → 1
```

Many synchronous circuits update state on rising edges.

## 3. Create an 8-bit register

Create a separate blank project named `ASIC 101 register`, then use **File → New file** for:

```text
src/register8.v
```

with:

```verilog
module register8 (
  input  wire       clk,
  input  wire       rst_n,
  input  wire [7:0] d,
  output reg  [7:0] q
);

  always @(posedge clk) begin
    if (!rst_n)
      q <= 8'h00;
    else
      q <= d;
  end

endmodule
```

## 4. Understand the `always` block

This line:

```verilog
always @(posedge clk)
```

means:

> Execute this sequential behavior when a rising clock edge occurs.

The register does not continuously copy `d` to `q`.

It samples `d` on the clock edge.

## 5. Why `<=` instead of `=`

Inside clocked sequential logic we use **nonblocking assignment**:

```verilog
q <= d;
```

This is a core RTL convention.

Use:

```text
<=
```

for clocked registers.

Use blocking assignment:

```text
=
```

for ordinary combinational procedural logic.

The distinction matters when several state elements update on the same edge.

Nonblocking assignments evaluate their right sides using the old state, then update destinations together. In the explanatory fragment `q1 <= d; q2 <= q1;`, q2 receives the old q1, not the new d.

| Event, with d=7 | q1 after edge | q2 after edge |
| --- | --- | --- |
| Both reset | 0 | 0 |
| First rising edge | 7 | 0 |
| Second rising edge | 7 | 7 |

This is two registers in series. Blocking assignments in the same process could instead make q2 see the newly assigned q1 and misrepresent the intended pipeline.

## 6. What does `rst_n` mean?

The suffix `_n` commonly means the signal is active-low.

So:

```text
rst_n = 0
```

means reset is active.

Our reset is **synchronous** because it is checked only inside:

```verilog
always @(posedge clk)
```

Therefore, `q` resets on a clock edge while `rst_n` is low. It may be unknown before the first reset edge. A reset pulse entirely between rising edges is missed.

`!rst_n` is logical negation. For this one-bit signal it agrees with `~rst_n`; for a bus they differ: `!8'h0F` is one-bit 0, while `~8'h0F` is eight-bit F0.

## 7. Create a testbench

Create:

```text
tb/register8_tb.v
```

with:

```verilog
`timescale 1ns/1ps

module register8_tb;

  reg        clk;
  reg        rst_n;
  reg  [7:0] d;
  wire [7:0] q;

  integer errors;

  register8 dut (
    .clk   (clk),
    .rst_n (rst_n),
    .d     (d),
    .q     (q)
  );

  initial clk = 1'b0;
  always #5 clk = ~clk;

  initial begin
    $dumpfile("register8.vcd");
    $dumpvars(0, register8_tb);

    errors = 0;
    rst_n  = 0;
    d      = 8'hA5;

    @(posedge clk);
    #1;
    if (q !== 8'h00) begin
      $display("FAIL: reset did not clear q");
      errors = errors + 1;
    end

    rst_n = 1;
    d     = 8'h12;

    @(posedge clk);
    #1;
    if (q !== 8'h12) begin
      $display("FAIL: expected q=12, got q=%h", q);
      errors = errors + 1;
    end

    d = 8'hF0;

    // Before another rising edge, q must still hold the previous value.
    #2;
    if (q !== 8'h12) begin
      $display("FAIL: q changed without a rising edge");
      errors = errors + 1;
    end

    @(posedge clk);
    #1;
    if (q !== 8'hF0) begin
      $display("FAIL: expected q=F0, got q=%h", q);
      errors = errors + 1;
    end

    // A short synchronous reset pulse between rising edges is missed.
    #1; rst_n = 0;
    #1; rst_n = 1;
    #1;
    if (q !== 8'hF0) errors = errors + 1;

    if (errors == 0) begin
      $display("PASS: register8 passed 5 checks.");
      $display("VULKOS_RESULT: PASS");
    end else begin
      $display("VULKOS_RESULT: FAIL");
      $fatal(1, "%0d checks failed", errors);
    end

    $finish;
  end

endmodule
```

## 8. Simulate and read the timeline

Use **Tools → Icarus Verilog → Check**, then **Simulate**, with only this RTL and testbench in the project. Expect five checks and `VULKOS_RESULT: PASS`. Open **Inspect → Open waves**, expand `register8_tb`, and add clk, rst_n, d, q.

`always #5 clk = ~clk` toggles every 5 ns, so the complete period is 10 ns. Starting at 0 gives rising edges at 5, 15, and 25 ns. A testbench check at `@(posedge clk); #1;` observes the result 1 ns after the edge, after nonblocking updates have occurred.

| Time (ns) | Event | Expected q |
| --- | --- | --- |
| 0 | rst_n=0, d=A5; no rising edge yet | x in four-state simulation |
| 5 / checked at 6 | Reset sampled | 00 |
| 6 | Release reset, set d=12 | Remains 00 |
| 15 / checked at 16 | Capture 12, then set d=F0 | 12 |
| 18 | Check between edges | 12 |
| 25 / checked at 26 | Capture F0 | F0 |
| 27–28 / checked at 29 | Short reset pulse misses all rising edges | F0 |

Use this table to reason about behavior even if the waveform viewer is unavailable. Save the passing log and record that limitation.

## 9. The beginning of timing intuition

Imagine:

```text
register A
   ↓
combinational logic
   ↓
register B
```

After register A launches data, the data must propagate through the logic and reach register B in time.

The requested clock period controls how much time is available.

If the clock is too fast for the logic path, timing fails.

Later, **static timing analysis** will calculate this using cell and wire delays.

For now, keep the mental model:

```text
register → logic → register
```

## 10. Latency

If data is stored in a register, the output may appear one or more clock cycles after an input was presented.

That delay in cycles is called **latency**. State the reference event: this register captures data at an edge and exposes it just after that same edge. The later ALU wrapper captures inputs at edge N and exposes their computed result just after edge N+1: one full clock interval after input capture.

Latency is not automatically bad.

Registers are one of the main ways digital systems divide long operations into manageable timing stages.

## Before continuing

You should be able to explain:

- what a rising edge is
- why a register remembers data
- why clocked RTL uses `<=`
- what synchronous reset means
- why register-to-register paths matter for timing
