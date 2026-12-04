# Page 14 — Synthesis again, but now with real SKY130 standard cells

## What you are learning

Page 10 introduced generic synthesis. Now inspect the selected ALU run from Page 13.

Now LibreLane has synthesized it **for a real technology library**.

That difference is fundamental.

Generic synthesis asks:

```text
What Boolean/sequential structure implements the RTL?
```

Technology mapping asks:

```text
Which cells that actually exist in this process should implement that structure?
```

## 1. From abstract logic to library cells

Your RTL may contain:

```verilog
assign p = a ^ b;
```

The source code does not say what transistor layout should implement XOR.

The SKY130 standard-cell library provides already-designed physical cells for functions such as:

```text
inverters
buffers
NAND
NOR
AND
OR
XOR
multiplexers
flip-flops
clock buffers
```

After technology mapping, your netlist contains instances with names from the selected library.

You may see names beginning with:

```text
sky130_fd_sc_hd__
```

## 2. Find the synthesis step

Select the saved ALU run, open Analysis and Outputs, and find the synthesis summary/log. There may be multiple intermediate artifacts. Use their stage labels and contents, not a guessed numeric folder prefix.

In the course audit, `synthesis/post_dff.json` contained mapped flip-flops **and generic combinational cells**. A mapped register is evidence of partial mapping, not proof that the entire file is the final mapped netlist.

## 3. Identify the available netlist

Look in Outputs for Verilog/JSON associated with final synthesis or the final physical state. Open it and examine cell types. A `.v` extension alone does not distinguish source RTL from a gate-level netlist. Logical netlists often use `.nl.v`; physical netlists may use `.pnl.v` and include explicit power connections. Names vary.

Record the exact artifact, run ID, and stage. If only a partly mapped JSON is exposed, label it partly mapped and use the example in section 10. Do not claim to have inspected a missing final netlist.

## 4. Classify the cells

Use the output viewer's search for `sky130_fd_sc_hd__` and generic names beginning with `$`. Copy the cell-type statistics when available; otherwise make a small manual count from explicit instances and label its scope.

| Category | Example | What it establishes |
| --- | --- | --- |
| Generic logic | `$_AND_` | Boolean function, no chosen physical cell yet |
| Mapped combinational | `sky130_fd_sc_hd__and2_1` | Library AND cell chosen |
| Mapped sequential | `sky130_fd_sc_hd__dfxtp_2` | Positive-edge D flip-flop with a drive variant |
| Physical support | Fill/tap cells | Physical implementation support, not RTL logic |

The audit's post_dff example reported 270 cells, including 30 mapped flip-flops and remaining generic logic. Its reported area of 638.112 matched sequential area; **do not present that partial area as final total cell area**. This is an interpretation example from the audit, not an expected result for every run. Missing area models for generic cells prevent a complete mapped-area sum.

## 5. A standard-cell name contains information

A name such as:

```text
sky130_fd_sc_hd__buf_2
```

can be read conceptually as:

```text
sky130              process family
fd_sc               foundry digital standard cell
hd                  high-density library
buf                 buffer function
2                   drive-strength variant
```

Do not memorize every naming convention.

The important point is that synthesis is now choosing **real cells with real characterized timing and physical dimensions**.

## 6. Why are there multiple drive strengths?

A tiny inverter driving one nearby gate does not need the same transistor size as a buffer driving a large fanout.

A stronger cell can usually drive more capacitance or transition faster, but it often costs:

```text
more area
more input capacitance
more power
```

Physical-design optimization is full of tradeoffs like this.

## 7. Look for your registers

Your `alu_top` contains input and output registers.

Therefore the mapped design should contain sequential cells.

Search the cell count for names that correspond to flip-flops.

Do not worry if the exact cell type is different from what you expected.

Synthesis and optimization are allowed to choose equivalent cells. Count the declared register bits: 8+8+3 input bits plus 8 result bits and 4 flags = 31. But `negative` always equals y[7], including reset, so those two registered outputs can share one flip-flop. Thirty mapped flops can therefore be correct. Check actual equivalence/optimization evidence rather than treating source bit count as a mandatory cell count.

## 8. Why source hierarchy may disappear

You wrote modules such as:

```text
alu_top
alu_core
adder8
```

but after optimization the physical netlist may not preserve that hierarchy cleanly.

The tools may:

```text
flatten modules
propagate constants
merge equivalent logic
rewrite Boolean equations
resize cells
insert buffers
```

The contract is functional equivalence under the design constraints—not source-code prettiness.

## 9. Synthesis statistics are only the beginning

At this stage, you can count cells.

But a cell count alone does **not** tell you final ASIC area or performance.

Why?

Because physical design has not yet been fully considered in a cell count.

Real timing depends on:

```text
cell delay
wire length
wire resistance
wire capacitance
fanout
buffering
clock arrival
PVT corner
```

Real physical area also includes:

```text
cell footprints
spacing
power structures
routing resources
physical-only cells
```

## 10. Compare generic and mapped representations

This small illustrative mapping is independent of any missing hosted artifact:

| Function | Generic representation | Possible mapped representation |
| --- | --- | --- |
| y = a AND b | `$_AND_` | `sky130_fd_sc_hd__and2_1` |
| Positive-edge storage | `$_DFF_P_` | `sky130_fd_sc_hd__dfxtp_2` |

The generic cell specifies logic; the mapped cell has Liberty timing and LEF/GDS physical views. Mapping may choose a different equivalent gate network, not a one-for-one replacement. A synchronous reset can be implemented using input-selection logic ahead of a D flip-flop; the flop's name need not contain reset.

Explain which representation can be placed physically and timed against SKY130 characterization. If your run exposes both stages, attach excerpts; otherwise label this table as an illustrative example.

## 11. Save synthesis evidence

Create a table with **run ID, artifact, stage, cell type, count, count scope, area units, and area-model completeness**. Preserve the supporting log/JSON/netlist. Separate sequential, combinational, clock/buffer, and physical-only cells; later stages can change these counts.

If a total is not exposed, write NOT EXPOSED. Do not sum an incomplete model into a final area claim.

## Checkpoint

- [ ] you can explain generic synthesis vs technology mapping
- [ ] you classified the available netlist stage, or documented that it is not exposed
- [ ] you identified mapped cells and distinguished them from generic primitives
- [ ] you identified at least one sequential cell class
- [ ] you understand that multiple drive strengths trade area/power for electrical strength
- [ ] you understand why source hierarchy can change
- [ ] you saved a cell-count summary with scope and area limitations

## References

- Yosys: https://yosyshq.readthedocs.io/
- LibreLane PDKs and standard cells: https://librelane.readthedocs.io/en/stable/usage/about_pdks.html
- SKY130 standard-cell documentation: https://skywater-pdk.readthedocs.io/
