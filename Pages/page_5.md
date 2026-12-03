# Page 5 — Simulation and testbenches from zero

## What you are learning

Writing RTL is not enough.

You must test it.

On this page you will:

- create a testbench
- instantiate your design
- drive inputs
- check outputs automatically
- generate a waveform
- inspect the waveform in Vulkos

## 1. What is a testbench?

A testbench is HDL used to test another HDL module.

The module being tested is often called the:

```text
DUT
```

meaning:

```text
Design Under Test
```

Testbenches are not normally synthesized into the chip.

They are allowed to do simulation-only things such as:

```text
wait
print text
stop the simulator
generate arbitrary input patterns
compare actual and expected answers
```

## 2. Create the testbench

In the blank logic project containing only `src/logic_demo.v`, choose **File → New file** and create:

```text
tb/logic_demo_tb.v
```

with:

```verilog
`timescale 1ns/1ps

module logic_demo_tb;

  reg a;
  reg b;
  reg sel;

  wire y_and;
  wire y_or;
  wire y_xor;
  wire y_not;
  wire y_mux;

  integer errors;

  logic_demo dut (
    .a     (a),
    .b     (b),
    .sel   (sel),
    .y_and (y_and),
    .y_or  (y_or),
    .y_xor (y_xor),
    .y_not (y_not),
    .y_mux (y_mux)
  );

  task check_outputs;
    input exp_and;
    input exp_or;
    input exp_xor;
    input exp_not;
    input exp_mux;
    begin
      #1;

      if (
        y_and !== exp_and ||
        y_or  !== exp_or  ||
        y_xor !== exp_xor ||
        y_not !== exp_not ||
        y_mux !== exp_mux
      ) begin
        $display(
          "FAIL a=%b b=%b sel=%b | and=%b or=%b xor=%b not=%b mux=%b",
          a, b, sel,
          y_and, y_or, y_xor, y_not, y_mux
        );
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    $dumpfile("logic_demo.vcd");
    $dumpvars(0, logic_demo_tb);

    errors = 0;

    a = 0; b = 0; sel = 0;
    check_outputs(0, 0, 0, 1, 0);

    a = 0; b = 0; sel = 1;
    check_outputs(0, 0, 0, 1, 0);

    a = 0; b = 1; sel = 0;
    check_outputs(0, 1, 1, 1, 0);

    a = 0; b = 1; sel = 1;
    check_outputs(0, 1, 1, 1, 1);

    a = 1; b = 0; sel = 0;
    check_outputs(0, 1, 1, 0, 1);

    a = 1; b = 0; sel = 1;
    check_outputs(0, 1, 1, 0, 0);

    a = 1; b = 1; sel = 0;
    check_outputs(1, 1, 0, 0, 1);

    a = 1; b = 1; sel = 1;
    check_outputs(1, 1, 0, 0, 1);

    if (errors == 0) begin
      $display("PASS: logic_demo passed 8 cases.");
      $display("VULKOS_RESULT: PASS");
    end else begin
      $display("VULKOS_RESULT: FAIL");
      $fatal(1, "%0d test cases failed", errors);
    end

    $finish;
  end

endmodule
```

## 3. Understand DUT instantiation

This:

```verilog
logic_demo dut (
```

creates one instance of your RTL module inside the testbench.

The port connection:

```verilog
.a(a)
```

means:

```text
connect testbench signal a
to DUT port a
```

Named port connections are recommended because they are easier to read and harder to mix up than positional connections.

## 4. Why inputs are `reg` in this testbench

The testbench assigns values procedurally:

```verilog
a = 0;
b = 1;
```

In classic Verilog syntax, these procedurally assigned testbench signals are declared as `reg`.

That does **not** automatically mean a physical flip-flop exists.

Remember:

```text
testbench code is simulation code
```

## 5. Run the design and testbench together

Choose **Tools → Icarus Verilog → Check**, then **Simulate**. The log must reach `PASS: logic_demo passed 8 cases.` and `VULKOS_RESULT: PASS`. There are 2 × 2 × 2 = 8 combinations; the test includes each one.

Keep only this testbench in the project. A leftover counter or another testbench can call `$finish` before your checks complete. Moving files to `unused/` or changing the LibreLane top is not reliable isolation. Alternatively use **Tools → Verilator → Simulate** and pick `logic_demo_tb` explicitly. A Completed badge alone is insufficient.

The `initial` block runs once from time zero. `begin/end` groups statements. An `integer` is a simulation variable used here to count failures. A `task` is a reusable sequence of stimulus/checking statements; every call executes that sequence. `$finish` ends the entire simulation.

`!==` is case inequality: an unexpected `x` or `z` also counts as a mismatch. Ordinary `!=` can itself return unknown and hide an error in an `if`. `||` combines Boolean conditions; bitwise `|` operates separately on each bit of a vector.

## 6. What `#1` means here

Inside the testbench:

```verilog
#1;
```

advances simulation time by 1 ns because the first line sets `1ns/1ps`: a 1 ns time unit and 1 ps precision. This settling interval avoids checking in the same event as the input update; it does not model a measured gate delay.

We use it to allow combinational outputs to settle in the simulator before checking them.

It is a **simulation construct**.

It is not a statement that should be placed into normal synthesizable RTL.

## 7. Generate a waveform

These lines:

```verilog
$dumpfile("logic_demo.vcd");
$dumpvars(0, logic_demo_tb);
```

tell the simulator to record signals into:

```text
logic_demo.vcd
```

VCD means **Value Change Dump**. The zero in `$dumpvars(0, logic_demo_tb)` requests all hierarchy levels below this scope. Use the basename shown: the audit did not collect a dump written to a missing `build/` directory.

## 8. Open the native waveform viewer

After simulation choose **Inspect → Open waves**. Expand `logic_demo_tb`, add `a`, `b`, `sel`, and all five `y_...` signals, then fit the time range. The eight cases each last 1 ns. If the viewer uses ps, 1000 ps = 1 ns.

For example, with a=0, b=1, sel=0 the outputs AND/OR/XOR/NOT/MUX are 0/1/1/1/0. Changing only sel to 1 changes MUX to 1. This expected-value trace is also your fallback if the viewer is unavailable; retain the passing text log and mark the waveform NOT EXPOSED.

Save a screenshot outside Inputs. If no waveform appears, check the basename, dump scope, log, and whether another testbench ended the simulation. Do not invent a path to a missing artifact.

## 9. Text checks and waveforms have different jobs

A self-checking testbench tells you:

```text
PASS
or
FAIL
```

A waveform helps you answer:

```text
why?
```

For larger designs, you generally want both.

## 10. Learn what an `x` means

HDL simulators can represent:

```text
x = unknown
```

An `x` often appears because:

- a register was never reset
- a signal was never assigned
- multiple conflicting drivers exist
- unknown data propagated through logic

Do not automatically ignore `x`.

It is often telling you that the testbench or RTL has a real problem.

Run this complete experiment as `tb/four_state_tb.v` in its **own blank project**, using **Icarus Simulate**. It has no DUT dependency. Do not run it under Verilator or beside the logic test.

```verilog
`timescale 1ns/1ps
module four_state_tb;
  reg uninitialized;
  wire undriven;
  initial begin
    #1;
    $display("uninitialized=%b undriven=%b", uninitialized, undriven);
    if (uninitialized !== 1'bx || undriven !== 1'bz) begin
      $display("VULKOS_RESULT: FAIL");
      $fatal(1, "Use a four-state simulator such as Icarus");
    end
    $display("VULKOS_RESULT: PASS");
    $finish;
  end
endmodule
```

Expected text: `uninitialized=x undriven=z`. The test intentionally recognizes these states; the functional logic test instead rejects unexpected unknowns.

## Checkpoint

- [ ] The logic test checks all eight combinations and prints the passing marker.
- [ ] I have saved its source and result log.
- [ ] I inspected the VCD or recorded the viewer limitation with the expected trace.
- [ ] The isolated Icarus experiment shows x and z.

A local simulator executable, GTKWave installation, and `build/` folder are not required.

## Before continuing

You should understand:

- DUT
- testbench
- simulation-only code
- self-checking tests
- VCD waveforms
- why waveforms help debug failures
