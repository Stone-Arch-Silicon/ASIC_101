# Page 20 — Parasitics and static timing analysis

## What you are learning

A routed wire is not ideal.

It has electrical behavior.

After routing, the tools can estimate that behavior from the physical geometry and perform much more realistic timing analysis.

This page connects three ideas:

```text
physical wires
→ parasitic RC
→ timing delay
```

## 1. What are parasitics?

In ideal RTL, a wire has no delay.

In real silicon, interconnect has unwanted but unavoidable electrical properties.

The two most important introductory effects are:

```text
R = resistance
C = capacitance
```

Together they contribute to signal delay and transition behavior.

## 2. Why long wires are usually more expensive

A longer wire generally contains more physical material and interacts with more surrounding conductor area.

That tends to increase parasitic effects.

Therefore placement and routing can change performance even when the logical Boolean function is identical.

## 3. What OpenRCX does

LibreLane uses parasitic extraction tooling such as OpenRCX to estimate interconnect resistance and capacitance from the routed design.

The extracted information can be represented in files such as:

```text
SPEF
```

SPEF stands for **Standard Parasitic Exchange Format**.

You do not need to read a full SPEF by hand.

You need to understand what it represents.

## 4. Locate extraction evidence

In the saved ALU run, find extraction and post-route STA stages. Inspect Outputs for SPEF and corresponding reports. Multiple SPEFs may represent different RC corners. Download them when offered; do not assume a `final/` directory or a particular filename exists in the hosted file tree.

If SPEF is not exposed, record NOT EXPOSED and use the post-route timing report as evidence that its stated extraction model was used. Do not invent an artifact path.

## 5. What is a timing corner?

Transistor and wire behavior changes with operating and manufacturing conditions.

Timing analysis therefore considers different **corners**.

A PVT corner describes:

```text
Process
Voltage
Temperature
```

For example, SKY130 timing libraries include characterized conditions representing different process speeds, voltages, and temperatures.

Interconnect extraction can also have minimum/nominal/maximum RC assumptions.

The point is not to trust one perfect “delay number.”

The implementation must be considered under relevant operating conditions. Decode a label such as `max_ss_100C_1v60` as maximum interconnect RC, slow-slow transistor corner, 100 °C, 1.60 V. Preserve the exact corner for each number. The aggregate worst setup and aggregate worst hold may come from different corners.

## 6. What Static Timing Analysis does

**Static Timing Analysis (STA)** checks timing paths mathematically without requiring you to simulate every possible input vector.

STA knows things such as:

```text
clock constraints
cell delays
wire delays
setup requirements
hold requirements
clock arrival times
```

It propagates timing information through the design and checks whether constraints are met.

## 7. Four useful timing-path categories

A timing path can conceptually be:

```text
input  → output
input  → register
register → output
register → register
```

For ASIC 101, the registered `alu_top` gives you meaningful register-to-register paths through the ALU logic.

## 8. Slack: setup and hold use different subtraction orders

| Check | Slack equation | Requirement |
| --- | --- | --- |
| Setup | required time - latest data arrival | Data must arrive early enough before capture. |
| Hold | earliest data arrival - required time | New data must not arrive too soon after capture. |

Positive slack satisfies the modeled requirement; zero is the boundary; negative slack is a violation. Slack is margin, not path delay. Page 18's worked example gives +0.36 ns setup and -0.08 ns hold; a path can pass one and fail the other.

## 9. Worst slack, WNS, and TNS

**Worst slack** is the smallest slack in the reported set and may be positive. **Worst Negative Slack (WNS)** is often clipped to zero when no violations exist: `min(0, worst_slack)`. Some interfaces use WNS as a loose label for worst slack; record the actual field and definition.

For path slacks +0.20, -0.10, -0.35 ns, the worst is -0.35 ns. If all slacks are positive, worst slack can be +0.20 ns while clipped WNS is 0.

**Total Negative Slack (TNS)** summarizes violating endpoints according to the tool's counting convention. Do not independently sum every displayed path: several paths can share an endpoint. Zero TNS does not mean zero path delay.

## 10. Select final timing in Vulkos

Select the saved run, then **Inspect → Open analysis → Timing/STA**. In the **Data file** selector choose **post** for the final routed analysis; pre and middle are earlier estimates. The sidebar/docked Timing card may summarize another stage, so record its stage label.

Read setup and hold separately: worst slack, TNS, violating endpoints, and corner. The official timing guide uses ns; retain the explicit UI/report unit in your evidence. Do not silently infer units from a decimal's magnitude.

If a row labeled “Reg to Reg Paths” shows a decimal, do not treat it as a path count or invent a meaning. Use explicitly labeled worst-slack fields and detailed path reports. Ambiguous platform labels remain a platform issue; record the raw label/value and mark interpretation UNKNOWN.

## 11. Read one timing path

In the Timing/STA critical-path table, choose **Setup** or **Hold**, select a corner, and click a path row. Record startpoint, endpoint, path type, arrival, required, slack, and the listed cell/net contributions. The detailed table may expose fanout, capacitance, slew, incremental delay, and cumulative total. Preserve their units. If native layout offers “critical path to draw,” choose the same path/corner before relating cells to geometry.

This illustrative setup path is not an ALU measurement:

| Event | Increment (ns) | Cumulative arrival (ns) |
| --- | --- | --- |
| Launch clock reaches FF | 0.10 | 0.10 |
| Clock-to-Q | 0.08 | 0.18 |
| First net | 0.04 | 0.22 |
| Combinational cell | 0.30 | 0.52 |
| Final net | 0.06 | 0.58 |

At a 1.00 ns period with capture latency 0.12 ns, setup 0.07 ns, and uncertainty 0.03 ns, required = 1.00 + 0.12 - 0.07 - 0.03 = 1.02 ns. Slack = 1.02 - 0.58 = +0.44 ns.

Trace clock launch → cell and net delays → destination → comparison with the requirement. If the hosted detailed path is not exposed, use this worked example for the explanation and explicitly record that no actual path was inspected.

## 12. Cell delay vs net delay

A timing path is not only gates.

It contains:

```text
cell delay
+
interconnect/net delay
```

This is why a logically elegant design can still perform poorly after bad physical placement or routing.

## 13. What is the critical path?

For setup timing, the critical path is typically the path with the smallest setup slack.

In your ALU it may involve:

```text
input register
→ arithmetic logic
→ ALU result selection
→ output register
```

Do not assume the ripple-carry chain is automatically the final critical path.

Synthesis and physical implementation may restructure the logic.

**Measure the implemented design.**

## 14. Timing closure

Timing closure means iterating the design and physical implementation until required timing constraints are satisfied.

Possible changes include:

```text
RTL architecture
pipelining
cell sizing
buffering
placement
routing
clock tree
floorplan
constraints
```

A production design can require many iterations.

## 15. Save timing evidence

Create:

```text
reports/page20_timing_notes.md
```

Record:

```text
clock period
clock frequency
worst setup slack
worst hold slack
run ID and exact source/config snapshot
analysis stage (post)
setup corner and hold corner separately
report/UI field names and units
critical-path startpoint
critical-path endpoint
major logic/cells on the critical path
```

If timing is violated, do **not** hide it.

Write:

```text
TIMING VIOLATION PRESENT
```

and explain where.

That is better engineering than pretending the run is clean.

## Checkpoint

- [ ] you understand parasitic R and C
- [ ] you preserved SPEF when exposed, or documented its absence
- [ ] you know what a PVT corner represents
- [ ] you can define STA
- [ ] you can define slack
- [ ] you understand setup and hold are separate checks
- [ ] you analyzed an actual timing path or labeled the worked example as the fallback
- [ ] you recorded timing evidence and any violations

## References

- LibreLane timing corners: https://librelane.readthedocs.io/en/stable/usage/timing_corners.html
- LibreLane timing closure: https://librelane.readthedocs.io/en/stable/usage/timing_closure/
