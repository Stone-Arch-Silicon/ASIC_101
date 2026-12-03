# Page 19 — Routing: turn logical nets into legal metal and vias

## What you are learning

Placement gives cells coordinates.

But the pins are not electrically connected until metal is routed between them.

Routing transforms:

```text
logical connectivity
```

into:

```text
physical conductive geometry
```

## 1. A net becomes geometry

At RTL:

```verilog
wire carry;
```

At the logical netlist level:

```text
output pin of cell A
connects to
input pin of cell B
```

After detailed routing, that connection becomes a physical path containing:

```text
metal segments
tracks
vias
layer changes
```

## 2. Routing layers

A modern process contains multiple metal layers.

The layers are stacked vertically above the transistors.

Conceptually:

```text
upper metal
-----------
metal
-----------
metal
-----------
lower metal
-----------
transistors
```

Different layers can have different:

```text
preferred directions
width rules
spacing rules
resistance
capacitance
allowed uses
```

## 3. Preferred directions

Routing systems often encourage alternating preferred directions between adjacent layers.

For example, one layer may favor horizontal routes while the next favors vertical routes.

Conceptually:

```text
M2: horizontal
M3: vertical
M4: horizontal
M5: vertical
```

This sequence is only an illustration, not a SKY130 layer assignment. Record the actual routing layer names, preferred directions, and allowed signal/power use from your run configuration or technology LEF when exposed. If that data is absent, mark it NOT EXPOSED rather than inferring rules from colors.

The PDK defines the real rules.

The important idea is that layer structure helps organize a massive routing problem.

## 4. Global routing

Global routing decides approximate paths and resource usage.

Think:

```text
this net should travel through these routing regions
```

It is concerned with capacity and congestion before assigning every exact shape.

## 5. Detailed routing

Detailed routing assigns legal physical tracks, wires, and vias.

Now the tool must obey manufacturing constraints such as:

```text
minimum width
minimum spacing
via enclosure
routing-grid legality
obstructions
minimum area
```

**Via enclosure** requires surrounding metal to extend beyond a via cut by a required margin; merely touching the cut is insufficient. **Minimum area** requires enough total metal polygon area, even when its width is legal. For a purely illustrative rule, a 0.2 × 0.2 µm via cut with 0.1 µm enclosure needs at least a 0.4 × 0.4 µm enclosing rectangle. These numbers are not SKY130 rules.

This is where an approximate routing plan becomes actual mask geometry.

## 6. Find routing evidence

In the saved run's stage list/logs locate global routing, detailed routing, and antenna checking/repair. Record what actually ran and the artifact names. Initial violations, repair attempts, and final remaining violations are different quantities.

## 7. Inspect routing in the native 2D viewer

Choose **Inspect → 2D interactive layout**. Fit the design, then toggle individual **Metal layers** and the **Power grid** separately. Find one signal by name and click its route. The net inspector can show its driver, receiving pins, and connected geometry when supported.

Record the actual layer names and follow vias between layers. A layer visibility change is a different view of the same final artifact, not a new flow stage. If connectivity inspection is unavailable, limit your claim to visible geometry.

## 8. Inspect 3D geometry

Use **Inspect → Open 3D GDS** when available. Toggle layers and rotate/zoom to understand the stacked geometry and vias. Use 2D connectivity inspection for electrical-net claims; a 3D image alone does not prove two touching-looking shapes are connected.

No desktop KLayout installation is required. If only one native viewer is exposed, use it and document the other as unavailable.

## 9. What happens in congestion?

If too many nets compete for a region, detailed routing may need to:

```text
detour
change layers
add vias
lengthen wires
```

Those detours can worsen timing and power.

Severe congestion can prevent clean routing altogether.

That is why placement quality and floorplan density matter.

## 10. What is an antenna violation?

During fabrication, long pieces of partially constructed interconnect can collect electrical charge before all connections are complete.

That charge can potentially damage thin transistor gate oxides.

This manufacturing issue is known as the **antenna effect**.

Antenna checking asks whether routing geometry violates process antenna rules.

Repair may involve techniques such as:

```text
routing changes
layer hopping
antenna diodes
```

depending on the flow and process.

An antenna violation can be repaired during routing. Preserve the **final remaining** violation count separately from the number originally detected or repaired. A diode instance by itself does not prove the final check passed.

## 11. Routing creates the parasitics that timing must analyze

Before routing, a net is largely an abstract connection.

After routing, it has real geometry.

That geometry creates:

```text
resistance
capacitance
coupling effects
```

The next page extracts those effects and feeds them into timing analysis.

## 12. Save routing evidence

When the viewer is available, save two views of the same final routed artifact and label the run/stage:

```text
screenshots/routing_all_layers.png
screenshots/routing_few_layers.png
```

Create:

```text
reports/page19_routing_notes.md
```

Answer:

1. What is the difference between global and detailed routing?
2. What is a via?
3. Why do routing layers have rules and preferred directions?
4. How can congestion hurt timing?
5. What is the antenna effect at a high level?

## Checkpoint

- [ ] you understand global vs detailed routing
- [ ] you understand metal layers and vias
- [ ] you found routing-related stages
- [ ] you inspected available native routing/connectivity
- [ ] you inspected native final geometry or documented the viewer limitation
- [ ] you know what an antenna violation represents
- [ ] you saved routing screenshots and notes

## References

- OpenROAD global routing: https://openroad.readthedocs.io/
- OpenROAD detailed routing: https://openroad.readthedocs.io/
- SKY130 PDK documentation: https://skywater-pdk.readthedocs.io/
