# Page 17 — Placement: decide where every standard cell goes

## What you are learning

After synthesis, the netlist says:

```text
cell A connects to cell B
cell B connects to cell C
```

Placement adds coordinates:

```text
cell A → location (x1, y1)
cell B → location (x2, y2)
cell C → location (x3, y3)
```

Those coordinates matter because physical distance affects routing, delay, congestion, and power.

## 1. Placement is an optimization problem

A placer tries to satisfy many competing goals:

```text
short wires
low congestion
legal density
good timing
routing access
physical legality
```

There is rarely one perfect placement.

EDA tools search for a good solution.

## 2. Why not place all connected cells directly beside each other?

Because every cell is part of many constraints at once.

A cell may connect to:

```text
several logic neighbors
clock
power
I/O pins
high-fanout nets
```

Packing one cluster tightly may make another net impossible to route cleanly.

Physical design is a global optimization problem. **Fanout** counts driven sink pins, not necessarily distinct cells. Electrical load also includes pin capacitance and wire capacitance: equal fanout can have different load when sink types or wire lengths differ.

## 3. Global placement

Global placement determines approximate cell locations while optimizing objectives such as wirelength and density.

At this stage, cells may not yet be perfectly legal on the placement grid.

Think:

```text
find good neighborhoods
```

rather than:

```text
snap every cell to its final exact site
```

## 4. Detailed placement

Detailed placement legalizes the design.

Cells are moved onto valid sites and overlaps are removed while trying not to destroy the quality of global placement.

Think:

```text
turn the approximate solution into a physically legal one
```

## 5. Why wirelength matters

Long wires tend to create more parasitic resistance and capacitance.

That can increase:

```text
delay
dynamic power
routing resource usage
```

Shortening important connections is therefore valuable.

But shortest-total-wirelength is not the only objective.

## 6. What is congestion?

Routing resources are finite.

Imagine a city where ten highways all need to pass through the same narrow corridor.

The physical-design equivalent is routing congestion.

Too many nets competing for too few tracks can cause:

```text
detours
longer wires
timing degradation
routing failure
DRC problems
```

## 7. Find placement stages

In the selected run's stage list/logs locate global placement, detailed placement, and repair/optimization steps. Names vary by flow release. Record their actual names and completion states; the browser route does not use `find` or `grep` commands.

## 8. Inspect cell locations in Vulkos

Use **Inspect → 2D interactive layout** when available. Zoom into standard-cell rows, click a cell, and read its type, size, and connections in the inspector. Use **Colour cells by → Kind** to separate categories; the **Find signal or cell** field can locate an instance.

If only final GDS is available, title your image “final cell placement,” not “post-placement stage.” An actual placement-stage snapshot is optional. If the native inspector is unavailable, describe the known cell classes below and record that limitation.

## 9. Why did extra cells appear?

Physical implementation can insert cells that were not explicitly described in your RTL.

Examples include:

```text
buffers
clock buffers
filler cells
tap cells
endcaps
diode/antenna-repair structures
```

Some optimize timing or electrical behavior.

Others satisfy physical/manufacturing requirements.

A small name legend helps you inspect the result:

| Name/function | Purpose |
| --- | --- |
| buf | Signal buffering/drive or timing repair |
| clkbuf | Clock distribution |
| fill | Fill physical gaps and preserve row structures |
| tap | Tie transistor bodies/wells to supply |
| diode | May support antenna repair; confirm its connection |
| dfxtp | Positive-edge storage |

Fill and tap cells may be hidden by default in the native viewer. A visible rectangle count is therefore not a complete cell census. Compare explicit report counts at named stages, separating logic, sequential, clock/buffer, and physical-only categories.

## 10. Placement changes timing before routing is even finished

Suppose a path is:

```text
FF1 → logic A → logic B → FF2
```

If the cells are placed close together, the wires can be shorter.

If they are spread across the block, net delay can grow.

That is why timing optimization does not stop after synthesis.

## 11. Density is local, not only global

A design may have low average utilization and still have one congested hotspot.

For example:

```text
left half: mostly empty
right corner: extremely dense
```

Average utilization alone cannot describe local routability.

This is why placement tools use density and congestion maps. Such a heatmap is not guaranteed in Vulkos. If absent, use the conceptual example above and record NOT EXPOSED; cell coloring is not a congestion measurement.

## 12. Save placement evidence

Save:

```text
screenshots/placement.png
```

If your selected run exposes a genuine congestion/density map, save an additional image with its stage, scale and units:

```text
screenshots/placement_heatmap.png
```

Then create:

```text
reports/page17_placement_notes.md
```

Answer:

1. What is the difference between global and detailed placement?
2. Why does placement affect timing?
3. What is routing congestion?
4. Why can physical design insert buffers that are absent from your RTL?
5. Why can low average utilization still contain a local hotspot?

## Checkpoint

- [ ] you understand global vs detailed placement
- [ ] you understand why placement affects wirelength and delay
- [ ] you understand congestion conceptually
- [ ] you found the placement stages
- [ ] you inspected native cell locations or documented the unavailable view
- [ ] you know why extra cells may appear after physical optimization
- [ ] you saved placement evidence with correct stage and cell-count scope

## References

- OpenROAD global placement: https://openroad.readthedocs.io/
- OpenROAD detailed placement: https://openroad.readthedocs.io/
