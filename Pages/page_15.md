# Page 15 — Floorplanning: give the circuit a physical home

## What you are learning

Synthesis tells you **what cells are connected**.

It does not tell you where those cells physically live.

Floorplanning creates the physical canvas for the design.

This is where coordinates, boundaries, rows, and pins enter the story.

## 1. Die and core

Your configuration used:

```json
"DIE_AREA":  [0, 0, 150, 150],
"CORE_AREA": [10, 10, 140, 140]
```

The coordinate arrays specify lower-left and upper-right corners, in µm. The die spans 0–150 on both axes (150 × 150 µm). The core spans 10–140 (130 × 130 µm), leaving a nominal 10 µm margin on each side.

The **die** is the outer physical boundary of this hardened block.

The **core** is the region where standard-cell placement occurs.

## 2. Why not place cells anywhere?

Standard cells are designed to sit on legal placement rows and sites.

Think of the core like graph paper with a manufacturing-defined grid.

Cells cannot simply be dropped at arbitrary continuous coordinates.

They must align to legal placement locations.

## 3. What is a row?

A standard-cell row is a horizontal strip containing legal placement sites.

Conceptually:

```text
row 5: |__|__|__|__|__|__|__|__|__|
row 4: |__|__|__|__|__|__|__|__|__|
row 3: |__|__|__|__|__|__|__|__|__|
row 2: |__|__|__|__|__|__|__|__|__|
row 1: |__|__|__|__|__|__|__|__|__|
```

Different standard cells occupy one or more site widths.

## 4. Why rows often flip orientation

Adjacent rows commonly alternate orientation so power rails line up correctly.

You may see cells mirrored vertically in alternating rows.

That is not a bug.

It is part of how standard-cell architectures are constructed.

## 5. What are tap and endcap cells?

Not every cell computes logic.

Physical design uses special cells too.

### Tap cells

Tap cells provide well/substrate connections needed to keep transistor bodies properly tied to power rails. A well or substrate is semiconductor material forming a transistor body; its potential must be controlled even though it is not a logic input.

### Endcap cells

Endcap cells terminate standard-cell rows in a legal way and help satisfy edge-related physical rules.

These are examples of **physical-only cells**.

They exist because silicon is physical, not because your Boolean equations requested them.

## 6. Locate floorplan evidence

Select your Page 13 run. In its stage list/logs look for floorplan initialization, I/O placement, and tap/endcap insertion. Record stage names actually present. Outputs may not expose intermediate databases or screenshots; absence is a visibility limitation, not evidence that floorplanning was skipped.

## 7. Inspect geometry in Vulkos

Open **Inspect → 2D interactive layout**, or the available 3D GDS viewer. Use fit, pan, and zoom to examine the block boundary, cells, and I/O pin shapes. Record whether you are viewing final GDS or a real floorplan-stage artifact.

The configured rectangle is a target. Reported boundaries/rows may be aligned to legal manufacturing grids; compare coordinates and units instead of declaring a discrepancy from a rounded screenshot. Do not infer an exact core boundary if the viewer does not expose it.

## 8. Intermediate views are conditional

If Outputs contains a floorplan DEF/ODB or stage screenshot and Vulkos can display it, inspect that stage. If no native viewer is available for an ODB, preserve the artifact and mark its visualization NOT EXPOSED. A desktop OpenROAD session is optional.

When only final layout is available, capture **final layout showing floorplan geometry**, not “floorplan stage.” Hiding routing in final GDS does not reconstruct the earlier state. You can still explain rows, legal sites, die/core geometry, and whitespace from this lesson.

## 9. What does utilization mean geometrically?

Imagine the available core area is:

```text
A_core
```

and the total placeable standard-cell area is:

```text
A_cells
```

Then a simplified utilization intuition is:

```text
utilization ≈ A_cells / A_core
```

A design at very high utilization leaves little whitespace.

Whitespace is not always wasted.

It gives the implementation room for:

```text
buffer insertion
clock cells
routing access
congestion relief
timing repair
```

## 10. Why our floorplan is intentionally oversized

This ALU is tiny.

A highly optimized commercial floorplan would probably be much smaller than the teaching floorplan.

We intentionally gave it room so you can clearly see:

```text
rows
power straps
cell clusters
routing
clock structures
```

Later, Page 24 turns area into an engineering experiment.

## 11. Input/output pins are physical objects too

At RTL, a port is just a named interface:

```verilog
input wire [7:0] a;
```

At physical design, those signals need physical pin shapes on metal layers.

Pin placement affects routing because every signal has to reach its pin.

For a macro embedded inside a larger chip, these pins become the physical interface to the surrounding design.

## 12. Save floorplan evidence

Save a screenshot showing:

```text
die boundary
core boundary
rows
some visible cells/pins
```

outside Inputs, with a filename such as `floorplan_geometry_final.png` when the source is final GDS. Include run ID, stage and visible limitations in the caption. If rows or core outlines are not exposed, say so; do not label guessed features.

Then create:

```text
reports/page15_floorplan_notes.md
```

and answer:

1. What is the die?
2. What is the core?
3. Why do rows exist?
4. Why does a low-utilization design contain whitespace?
5. Name two types of physical-only cells.

## Checkpoint

- [ ] you can distinguish die area from core area
- [ ] you understand placement rows and sites
- [ ] you know what tap and endcap cells are for
- [ ] you understand utilization conceptually
- [ ] you found floorplan-related steps in the run
- [ ] you inspected the available native layout geometry or documented the unavailable view
- [ ] you saved a correctly labeled screenshot (when exposed) and floorplan notes

## References

- LibreLane step variables: https://librelane.readthedocs.io/en/stable/reference/step_config_vars.html
- OpenROAD floorplanning documentation: https://openroad.readthedocs.io/
