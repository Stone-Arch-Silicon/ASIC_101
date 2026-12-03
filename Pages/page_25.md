# Page 25 — Final submission: reproducibility, engineering handoff, and tapeout readiness

## What you are learning

The final product of ASIC 101 is not merely:

```text
alu_top.gds
```

A professional hardware project must be understandable and reproducible by another engineer.

Your final submission should answer:

```text
What did you design?
How do we know the logic is correct?
How was it implemented?
Which tools and PDK were used?
What timing/area/power results were obtained?
Which physical checks passed?
What failed or remains uncertain?
Can another person reproduce it?
What remains before real fabrication?
```

## 1. Build a browser-course handoff

Keep this evidence outside active Vulkos Inputs. Git is optional; a clearly named folder/archive with exact files is acceptable.

| Saved location | Contents |
| --- | --- |
| `inputs/src/` | adder8.v, alu_core.v, alu_top.v |
| `inputs/tb/` | adder8_tb.v, alu_tb.v, alu_wave_tb.v, alu_top_tb.v |
| `inputs/config.json` | Full root configuration actually run |
| `variants/` | Separate exact snapshots for ripple, CLA, carry select |
| `reports/environment_record.md` | Page 12 environment and version record |
| `reports/verification/` | Result logs tied to each source snapshot |
| `reports/ppa_baseline.md` | Metrics with stage, corner, unit and assumptions |
| `reports/signoff_summary.md` | Named checks and explicit statuses |
| `reports/adder_architecture_comparison.md` | Controlled comparison and limits |
| `reports/artifact_manifest.md` | Downloaded outputs, run IDs, stages and missing items |
| `screenshots/` | Correctly labeled available views |
| `README.md` | Architecture, evidence, reproduction steps, unresolved issues |

Download important files individually if no project archive is offered. Include exact source/configuration and the generated evidence you cite; you need not preserve every disposable intermediate. Do not put generated netlists or old testbench variants back into active Inputs.

## 2. Identify the exact source snapshot

Give the handoff a revision/date label and list every input file. If using Git, record the commit and any modifications; a commit hash alone cannot identify uncommitted source. A non-Git snapshot must still contain the exact bytes used for each run.

Current editor contents are not proof of an older run's inputs. Associate every result with its own source/config snapshot and run ID.

## 3. Preserve environment_record.md

Use the Page 12 record with template, date, run IDs, PDK, library, and exposed LibreLane/Yosys/OpenROAD/simulator versions and revisions. Preserve resolved configuration when available. For each missing version write NOT EXPOSED.

This limitation can prevent exact future reproduction under a hosted upgrade; disclose it instead of inventing a version.

## 4. Record the exact configuration

Never report physical results without keeping the configuration that produced them.

Your final handoff should make it possible to answer:

```text
What clock period?
What die/core size?
What PDK?
What standard-cell library?
What RTL files?
What density/utilization settings?
```

## 5. Verification evidence

Your README should state the functional verification status explicitly.

For example:

```text
Adder unit test: PASS
ALU directed waveform test: PASS
ALU exhaustive combinational regression: PASS — 524,288 vectors
Registered wrapper: PASS — 37 reset/latency/flag checks
```

These lines are an example format, not results to copy. Attach actual passing markers and logs, and state the simulator and selected testbench. Each architecture must pass the same contract; the core test does not verify wrapper latency/reset.

## 6. PPA evidence

Include your baseline table and architecture-comparison table.

For each metric, identify:

```text
value
unit
corner/assumption where relevant
source report or metric file
run ID and source/config snapshot
analysis stage and cell/count scope
```

Do not write:

```text
power = 0.42
```

Write something more defensible:

```text
estimated power = 0.42 mW
source = <report>
corner/activity assumptions = <what the flow used>
```

if that information is available.

## 7. Timing evidence

Record:

```text
clock period
worst setup slack
worst hold slack
critical-path startpoint
critical-path endpoint
whether timing closed
```

If setup or hold fails, say so.

A failed timing result does not make the educational project worthless.

Hiding it does.

## 8. Physical-verification evidence

Include a table like:

```markdown
| Check | Result | Evidence |
|---|---|---|
| Detailed routing | PASS/FAIL | |
| Antenna | PASS/FAIL | |
| DRC | PASS/FAIL | |
| LVS | PASS/FAIL | |
| Setup timing | PASS/FAIL | |
| Hold timing | PASS/FAIL | |
```

Use PASS, FAIL, NOT RUN, NOT EXPOSED, or UNKNOWN as defined on Page 22. Include KLayout DRC/XOR separately when disabled. Do not use PASS without evidence or interpret absent reports as zero violations.

## 9. Explain the critical path

A strong final report does not only state slack.

Explain what the path physically contains.

For example:

```text
input register
→ arithmetic/carry logic
→ result-selection muxing
→ output register
```

Then explain whether cell delay or wire delay is significant when the detailed report supports it. If no detailed path is exposed, label the Page 20 worked example as illustrative and limit your actual-result claims to the available timing summaries.

If your architectural experiment changed the critical path, explain that too.

## 10. Explain the layout with honest captions

Use the Page 23 evidence timeline. Label each screenshot with run ID and actual stage. Use native Vulkos layout views; desktop KLayout is optional. A final-layout power/placement/clock view remains final-state evidence, not a historical intermediate snapshot.

Missing intermediate databases or viewers do not prevent course completion. Explain the stage and record its evidence limitation; do not fabricate six chronological screenshots.

## 11. Explain what the final GDS actually contains

Your final GDS is a physical layout representation of the hardened block.

It includes detailed geometry for the block and instantiated cells according to the flow's stream-out process.

But it does **not** magically mean you possess a complete consumer chip.

## 12. What remains before a real standalone tapeout?

Depending on the fabrication program and integration strategy, additional work can include:

```text
chip-level integration
pad ring or bump planning
I/O cells
ESD structures
power/ground pads
package planning
clock/reset entry strategy
analog interfaces if needed
foundry/shuttle-specific rules
waivers and signoff requirements
final top-level DRC/LVS/timing/power-integrity checks
manufacturing submission requirements
```

If the block is integrated into a wrapper such as a shuttle harness, the wrapper supplies some of these functions.

The integration rules are program-specific.

## 13. Hardened macro vs fabricated silicon

Use precise language.

These statements mean different things:

```text
“I wrote RTL.”
“I synthesized the RTL.”
“I completed place and route.”
“I generated GDS.”
“My block passed the listed open-source checks.”
“My design was submitted for fabrication.”
“My silicon was fabricated.”
“My packaged silicon was electrically tested.”
```

Do not collapse them into one claim.

## 14. Final README structure

A recommended final `README.md` outline is:

```markdown
# ASIC 101 — 8-bit ALU

## What this project is

## Architecture

## RTL hierarchy

## Verification

## Open-source toolchain

## PDK and standard-cell library

## LibreLane configuration

## Physical-design flow

### Synthesis
### Floorplan
### PDN
### Placement
### CTS
### Routing
### Parasitics and STA
### Signoff

## Baseline PPA

## Adder architecture experiment

## Critical-path analysis

## Physical verification summary

## Visual progression

## Reproduction instructions

## Known issues / unresolved warnings

## What remains before fabrication
```

## 15. Give exact browser reproduction steps

1. Create the named 4-bit Binary Counter reference and ALU projects as on Page 12.
2. Restore the snapshot's three design files under `src/`, using exactly one adder definition.
3. Restore one testbench at a time for Icarus, or use Verilator's explicit picker. Run Check and Simulate for adder, core, directed and wrapper tests; compare counts and result markers.
4. Restore the complete root config, including template fields and nested overrides; compare resolved settings.
5. Check compute availability, then **Tools → LibreLane → Run LibreLane**.
6. Select the new run, **Inspect → Open analysis**, choose post timing, and record final check statuses.
7. Open the available native 2D/3D layout, then download cited outputs and update the manifest.

State which environment versions cannot be pinned and what comparison differences that permits. No shell/Nix command is required for this route.

## 16. Final concept check

You are ready to finish ASIC 101 when you can answer all of these without guessing:

1. What is RTL?
2. What does a testbench do?
3. What is synthesis?
4. What is a standard cell?
5. What is a PDK?
6. What is the difference between die and core?
7. What is placement?
8. Why does a chip need a PDN?
9. Why is the clock given special physical treatment?
10. What is global vs detailed routing?
11. What are parasitic resistance and capacitance?
12. What does STA do?
13. What is setup slack?
14. What is hold timing?
15. What is DRC?
16. What is LVS?
17. What is the difference between LEF and GDS?
18. Why can two functionally identical adders have different PPA?
19. Why is a generated GDS not automatically a tapeout-ready standalone chip?
20. What evidence would you hand another engineer so they could reproduce your result?

If you can explain those questions and show the corresponding evidence from your project, you have completed the intended ASIC 101 learning loop.

## 17. Final completion checklist

### Required functional and engineering evidence

- [ ] Exact source/config snapshots are identifiable.
- [ ] Adder, exhaustive core, directed and wrapper tests pass with their expected counts.
- [ ] Each compared architecture passes the same tests.
- [ ] PDK/library and exposed versions are recorded; missing versions are labeled.
- [ ] Actual run status and any blocked/failed stages are recorded.
- [ ] Available final setup/hold metrics have stage, corner and units.
- [ ] Area/count/power results include scope and assumptions, or explicit missing statuses.
- [ ] Named physical checks distinguish PASS, FAIL, NOT RUN, NOT EXPOSED and UNKNOWN.
- [ ] Architecture conclusions use comparable evidence and label hypotheses.
- [ ] The artifact manifest, browser reproduction steps and known limitations are complete.
- [ ] The concept questions above can be explained in my own words.

### Conditional evidence

- [ ] Preserve available netlists, parasitics, detailed paths, stage views and GDS.
- [ ] Label unavailable artifacts/viewers; use the lesson's worked examples for explanation.
- [ ] Organize real stage views chronologically; identify final-only views as final.
- [ ] Distinguish estimated power/timing, hardened macro, fabrication and measured silicon.

### Handoff

Bring the README and saved evidence package to the Stone Arch Silicon course session and use the submission destination supplied by the course organizer. This page does not invent a public upload address or an automatic submission service. If a required hosted run is blocked by access/quota, record the blocker and completed learning work so the organizer can assess it.

Completing the educational report with documented limitations does not qualify the macro for fabrication; the integration program's checks remain separate.

## References

- LibreLane documentation: https://librelane.readthedocs.io/
- OpenROAD documentation: https://openroad.readthedocs.io/
- Yosys documentation: https://yosyshq.readthedocs.io/
- SKY130 PDK documentation: https://skywater-pdk.readthedocs.io/
- KLayout: https://www.klayout.de/
- Magic: http://opencircuitdesign.com/magic/
- Netgen: http://opencircuitdesign.com/netgen/
