# Page 24 — Engineering experiment: compare three adder architectures fairly

## What you are learning

You began ASIC 101 with a ripple-carry adder because it is easy to derive and verify from first principles.

Now you finally have enough background to ask a more interesting engineering question:

```text
Does a different adder architecture produce a better physical ASIC implementation?
```

This is where carry lookahead and carry select belong.

Not as early branches that beginners copy without context, but as a **controlled architecture experiment**.

## 1. The rule of a fair comparison

Change one primary variable at a time.

For this experiment, keep constant:

```text
same ALU behavior
same top-level registers
same testbench expectations
same PDK
same standard-cell library
same clock target
same floorplan
same LibreLane version
same physical-design settings
```

Change only:

```text
adder architecture
```

Then compare the resulting implementation.

## 2. Architecture A — Ripple Carry Adder

This is your baseline from Part 1.

Conceptually:

```text
bit 0 carry
   ↓
bit 1 carry
   ↓
bit 2 carry
   ↓
...
   ↓
bit 7 carry
```

Its strength is simplicity.

Its weakness is a potentially long serial carry dependency.

## 3. Architecture B — Block Carry Lookahead Adder

Carry lookahead introduces **propagate** and **generate** signals.

For bit `i`:

```text
p[i] = a[i] XOR b[i]
g[i] = a[i] AND b[i]
```

The carry recurrence is:

```text
c[i+1] = g[i] OR (p[i] AND c[i])
```

Instead of implementing every carry as a strictly serial full-adder chain, lookahead expands carry conditions so logic can evaluate more of the dependency in parallel.

Substitute c1 = g0 OR p0·cin into c2 = g1 OR p1·c1: c2 = g1 OR p1·g0 OR p1·p0·cin. Repeating substitution yields the expanded c3 and c4 equations below. These are Boolean expansions, so the carries can be evaluated through parallel gate networks; the high four-bit block still depends on the low block's carry.

For ASIC 101, use two 4-bit lookahead blocks.

Save the ripple snapshot outside active Inputs. For the CLA experiment, replace the contents of the single active `src/adder8.v` with the following complete file. Do not leave another adder8 definition in the project.

with:

```verilog
module cla4 (
  input  wire [3:0] a,
  input  wire [3:0] b,
  input  wire       cin,
  output wire [3:0] sum,
  output wire       cout
);

  wire [3:0] p;
  wire [3:0] g;
  wire [4:0] c;

  assign p = a ^ b;
  assign g = a & b;

  assign c[0] = cin;

  assign c[1] = g[0] | (p[0] & c[0]);

  assign c[2] = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c[0]);

  assign c[3] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & c[0]);

  assign c[4] = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0]) | (p[3] & p[2] & p[1] & p[0] & c[0]);

  assign sum = p ^ c[3:0];
  assign cout = c[4];

endmodule

module adder8 (
  input  wire [7:0] a,
  input  wire [7:0] b,
  input  wire       cin,
  output wire [7:0] sum,
  output wire       cout
);

  wire carry4;

  cla4 u_low (
    .a    (a[3:0]),
    .b    (b[3:0]),
    .cin  (cin),
    .sum  (sum[3:0]),
    .cout (carry4)
  );

  cla4 u_high (
    .a    (a[7:4]),
    .b    (b[7:4]),
    .cin  (carry4),
    .sum  (sum[7:4]),
    .cout (cout)
  );

endmodule
```

This is **block carry lookahead**, not one giant fully expanded 8-bit lookahead equation.

## 4. Architecture C — Carry Select Adder

Carry select trades extra hardware for reduced waiting on a later carry.

The idea is:

```text
compute upper result assuming carry-in = 0
compute upper result assuming carry-in = 1
when real carry arrives, select the correct result
```

Before synthesis, this structure contains three four-bit adders (12 full-adder stages) plus selection muxes, versus eight stages for an eight-bit ripple adder. The upper sums are calculated while the real lower carry is still traveling. When it arrives, only selection remains. Synthesis can optimize this structure, so these are architectural counts, not promised mapped cell counts.

For the carry-select experiment, replace the same active `src/adder8.v` after saving the previous variant snapshot.

One simple implementation is:

```verilog
module ripple4 (
  input  wire [3:0] a,
  input  wire [3:0] b,
  input  wire       cin,
  output wire [3:0] sum,
  output wire       cout
);

  wire [4:0] c;
  assign c[0] = cin;

  genvar i;
  generate
    for (i = 0; i < 4; i = i + 1) begin : GEN_FA
      assign sum[i] = a[i] ^ b[i] ^ c[i];
      assign c[i+1] = (a[i] & b[i]) | (a[i] & c[i]) | (b[i] & c[i]);
    end
  endgenerate

  assign cout = c[4];

endmodule

module adder8 (
  input  wire [7:0] a,
  input  wire [7:0] b,
  input  wire       cin,
  output wire [7:0] sum,
  output wire       cout
);

  wire       c4;

  wire [3:0] upper_sum_c0;
  wire [3:0] upper_sum_c1;
  wire       upper_cout_c0;
  wire       upper_cout_c1;

  ripple4 u_low (
    .a    (a[3:0]),
    .b    (b[3:0]),
    .cin  (cin),
    .sum  (sum[3:0]),
    .cout (c4)
  );

  ripple4 u_upper_c0 (
    .a    (a[7:4]),
    .b    (b[7:4]),
    .cin  (1'b0),
    .sum  (upper_sum_c0),
    .cout (upper_cout_c0)
  );

  ripple4 u_upper_c1 (
    .a    (a[7:4]),
    .b    (b[7:4]),
    .cin  (1'b1),
    .sum  (upper_sum_c1),
    .cout (upper_cout_c1)
  );

  assign sum[7:4] = c4 ? upper_sum_c1  : upper_sum_c0;
  assign cout     = c4 ? upper_cout_c1 : upper_cout_c0;

endmodule
```

## 5. Never compare unverified variants

Before physical implementation, every architecture must pass the **same functional testbench**.

Run the Page 7 adder test and all three Page 9 core/directed/wrapper tests unchanged. Expect 131,072 adder vectors, 524,288 core vectors, six directed cases and 37 wrapper checks for each architecture. Keep one testbench active for Icarus or select it explicitly under Verilator.

Do not create special expected values for one architecture.

The whole point is:

```text
same function
three implementations
```

## 6. Keep one active adder

The simplest browser workflow reuses one project and replaces only `src/adder8.v`. Before each replacement, save that variant's exact source, root config, test summaries, run ID, and outputs outside Inputs in ripple/CLA/carry-select evidence folders.

Alternatively create three separate projects from the same template and copy identical core/wrapper/config files into each. In every project use `src/adder8.v` as the sole adder definition. Do not keep inactive variant modules in Inputs and rely on folder names or extensions to exclude them.

## 7. Preserve the root configuration

Each run uses the same root `config.json` from Page 13, including inherited template fields and nested overrides. The physical source list stays:

```json
"VERILOG_FILES": [
  "dir::src/adder8.v",
  "dir::src/alu_core.v",
  "dir::src/alu_top.v"
]
```

This is a fragment of the existing root config, not a standalone JSON file. Do not use desktop `../../` paths or put multiple variant configs under Inputs and assume the runner selects one automatically. Save a full configuration snapshot for every run.

## 8. Run the same hosted flow

After verification, choose **Tools → LibreLane → Run LibreLane** for each variant. Keep the PDK/library, clock, floorplan, density, flow/check switches, and all exposed tool versions identical. Run the comparison close together and record available environment metadata; hosted upgrades may prevent exact version pinning. Treat an unexposed or changed version as a comparison limitation.

If one fails, record it. Do not change only that variant's settings and call the comparison controlled. If a common setting must change, rerun all three under that setting. Check quota before optional reruns.

## 9. Build the comparison table

Create:

```text
reports/adder_architecture_comparison.md
```

with:

```markdown
| Metric | Ripple | CLA | Carry Select |
|---|---:|---:|---:|
| Functional verification | | | |
| Clock constraint | 10 ns | 10 ns | 10 ns |
| Cell count | | | |
| Standard-cell area | | | |
| Worst setup slack | | | |
| Worst hold slack | | | |
| Estimated power | | | |
| Routed wirelength | | | |
| Buffer count | | | |
| DRC status | | | |
| LVS status | | | |
| Final flow status | | | |
```

For every column add run ID, source/config snapshot, stage, corner, units and count scope. The minimum comparison includes the verification results, actual flow status, common constraints, available final timing, available area/count, and explicit physical-check statuses. Use NOT EXPOSED/NOT RUN/UNKNOWN for missing fields. Do not copy synthesis-only area into one column and final area into another.

## 10. Do not assume the textbook winner

You may expect:

```text
ripple = smallest but slowest
carry select = larger but faster
carry lookahead = faster carry logic
```

Those are useful architectural intuitions.

But your actual 8-bit synthesized results may not follow the stereotype cleanly.

Why?

Because:

```text
8 bits is tiny
synthesis can rewrite logic
standard-cell choices matter
wire delay matters
physical placement matters
mux delay matters
library cells differ
```

The correct answer is the implemented evidence.

## 11. Inspect the critical path for each design

For every architecture, record:

```text
critical-path startpoint
critical-path endpoint
major cell sequence
cell delay contribution
net delay contribution
```

Then ask:

```text
Did changing the adder actually change the critical path?
```

It may not. If detailed path reports are unavailable, record that and restrict the conclusion to observed summary differences. A plausible carry-chain explanation is a hypothesis, not measured evidence.

Perhaps the output mux or another part of the ALU dominates.

That is precisely why physical implementation is valuable.

## 12. Optional experiment: tighten the clock

After the fair 10 ns comparison is complete, you can explore timing limits.

Try a common tighter period for all three, for example:

```text
8 ns
6 ns
4 ns
```

Do **not** blindly assume each will route successfully.

Record:

```text
which constraints close
where failures begin
how area/buffering changes
whether congestion appears
```

This turns the project into an actual architecture study.

## 13. Optional experiment: shrink the floorplan

You can also reduce the common die/core dimensions and rerun all three.

This explores:

```text
area pressure
utilization
congestion
routability
timing tradeoffs
```

Again, use identical physical constraints across designs.

## 14. Your engineering conclusion must explain *why*

Do not finish with:

```text
CLA got 0.7 ns better slack.
```

Explain what the evidence supports. If only aggregate metrics are available, state the measured difference and the limits; do not invent cell/wire causality.

A strong conclusion discusses evidence such as:

```text
cell count
logic depth
critical path
buffering
wire delay
muxing
placement
routing
```

## Checkpoint

- [ ] all three adders implement the same interface
- [ ] all three pass the same functional verification
- [ ] PDK/library and available tool versions match, or environment limits are disclosed
- [ ] all three use the same clock and physical constraints
- [ ] you collected comparable PPA and signoff metrics
- [ ] you inspected exposed paths, or limited conclusions to available metrics
- [ ] you separated observed evidence from architectural hypotheses
- [ ] any extra clock/floorplan experiment was applied fairly to every design

## References

- LibreLane synthesis exploration/timing tools: https://librelane.readthedocs.io/en/stable/reference/flows.html
- LibreLane timing closure: https://librelane.readthedocs.io/en/stable/usage/timing_closure/
