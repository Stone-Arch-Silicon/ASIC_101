# Page 10 — Synthesis with Yosys

## What you are learning

Simulation answers:

```text
Does my HDL behave correctly?
```

Synthesis asks:

```text
What hardware structure implements this HDL?
```

On this page you will learn how Yosys transforms RTL into a synthesized logic netlist. The browser exercise uses the synthesis output of your Page 13 run.

This is your first step from behavioral source code toward an actual implementation.

## 1. What synthesis does

Synthesis performs transformations such as:

```text
Verilog processes
        ↓
muxes, registers, arithmetic logic
        ↓
optimized Boolean network
        ↓
logic cells
```

First distinguish **generic synthesis** from **technology mapping**. Generic synthesis builds a logical circuit. Technology mapping selects real library cells. LibreLane performs both; the file you inspect may belong to either stage.

## 2. RTL is not a literal gate drawing

Suppose your RTL says:

```verilog
assign y = (a & b) | (a & c);
```

A synthesis tool may realize that this is equivalent to:

```text
a AND (b OR c)
```

and implement the smaller equivalent structure.

Synthesis is allowed to optimize the logic as long as the implementation preserves the intended behavior.

## 3. Read now; inspect your run after Page 13

Vulkos runs Yosys inside LibreLane. Read this lesson's concepts now, complete the environment and ALU run on Pages 12–13, then return to inspect the synthesis stage. You do not need a standalone generic-synthesis run to continue.

A desktop `.ys` file contains Yosys commands, not ordinary Tcl. It is not a Vulkos LibreLane hook, and placing it in Inputs will not automatically execute it. The hosted route uses the supported flow configuration.

For illustration, generic synthesis could represent an AND and a register with cells named `$_AND_` and `$_DFF_P_`. These are logical primitives, not SKY130 layout cells. Technology mapping replaces supported primitives with characterized library cells; the next pages explain those views. This example is conceptual, not a promised intermediate output filename.

## 4. Locate the synthesis stage

After Page 13, select that saved ALU run. In Outputs or the run's Analysis workspace, locate synthesis logs, statistics, and any synthesized Verilog/JSON. Record exact artifact names and stage labels. Do not type `yosys`, `grep`, or `tail` into Terminal.

A standalone SVG or generic netlist may not be exposed. Use the conceptual example here and the actual synthesis statistics available in the run; mark each unavailable artifact NOT EXPOSED.

## 5. Read statistics in context

Open the synthesis log or summary and use the viewer's search for `stat`, `alu_top`, `Number of cells`, `warning`, and `error`. Read the surrounding lines.

Wire count counts named nets; wire-bit count counts their total bit width. Cell count counts instances at that stage, which can be generic or mapped. A hierarchy-level count may differ from a flattened whole-design count. Record stage, scope, cell-type names, and units rather than memorizing one number.

## 6. Inspect a netlist, when exposed

Open the generated Verilog or JSON under the selected run's Outputs. Structural instances and wires replace much of the behavioral RTL. Record whether cell names are generic primitives or library cells.

Do not edit generated files or put them into Inputs alongside the original RTL. Preserve the exact output used as evidence; regenerate implementation changes from the source.

## 7. Inspect connectivity

Use the available schematic viewer for your selected design/run. Trace an input register, combinational logic, and an output register. Confirm which source or stage the viewer represents: an RTL schematic is not automatically the final mapped netlist.

If a schematic is unavailable, use the module hierarchy from Page 8 and a netlist excerpt. The learning objective is the connection graph; no desktop SVG generator is required.

## 8. What happened to `always` blocks?

Synthesis does not manufacture an “always block.”

An `always` block is HDL syntax used to describe behavior.

For example:

```verilog
always @(posedge clk)
  q <= d;
```

is recognized as sequential storage behavior.

The synthesized design contains register elements representing that behavior.

Similarly:

```verilog
case (op)
```

may synthesize into muxing and logic.

## 9. What happened to the ripple-carry adder?

Use the output viewer search for `u_adder`, if hierarchy names are retained.

Depending on synthesis optimizations and hierarchy handling, the original source structure may be transformed, flattened, renamed, or optimized.

Source-code hierarchy is useful to humans.

The synthesis tool is allowed to change internal implementation structure while preserving functionality.

## 10. Generic synthesis is not ASIC technology mapping

This page has **not yet** answered:

```text
How large is the ASIC?
How fast is it in SKY130?
How much power does it use?
Which exact standard cells are used?
Where are the cells physically placed?
How long are the wires?
```

Those questions require:

```text
a process design kit
a standard-cell library
timing models
physical models
constraints
place and route
parasitic extraction
timing analysis
```

That is the next half of ASIC 101.

## 11. Synthesis sanity checks

Read each relevant warning with its file and line context.

| Message class | Action |
| --- | --- |
| Missing module, duplicate definition, conflicting drivers | Fix source selection or RTL before proceeding. |
| Latch inferred in alu_core | Check assignments on every path; this core should be combinational. |
| Undriven or unexpectedly unused signal | Trace connectivity; an ignored b input for NOT differs from a missing arithmetic connection. |
| Width truncation / signedness | Compare against the interface; do not dismiss an accidental lost carry. |
| Removed redundant logic | Explain why equivalent behavior is preserved; optimization can be legitimate. |

Keep a short warning/disposition record. A warning is neither automatically harmless nor automatically fatal.

## 12. Save the evidence

Save the synthesis log, available statistics, and the netlist/schematic used in your explanation, alongside the exact inputs and run ID. Generated working files can be regenerated only while the necessary tools, configuration, and dependencies remain available; the evidence cited in your report must be preserved.

No Git commit or local build directory is required for the browser checkpoint.

## Checkpoint

You should now be able to explain this transformation:

```text
RTL
 ↓
Yosys
 ↓
synthesized logic netlist
```

and also explain why this is **not yet** a physically implemented ASIC.

## References

- Yosys synthesis introduction: https://yosyshq.readthedocs.io/projects/yosys/en/latest/getting_started/example_synth.html
- Yosys `show` command: https://yosyshq.readthedocs.io/projects/yosys/en/latest/cmd/show.html
- Yosys command reference: https://yosyshq.readthedocs.io/
