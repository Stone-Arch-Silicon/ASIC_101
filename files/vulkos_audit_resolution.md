# Vulkos audit disposition

This change responds to the 183 entries in the December 2, 2026 ASIC 101 Vulkos confusion tracker and the associated 54-block command register. The ranges below cover every tracker ID. A course correction, a documented platform workaround, and an actual platform fix are different outcomes.

## Validation

The implementation was committed through the GitHub browser editor on `fix/vulkos-course-audit`.

- [Course checks at 267f54b](https://github.com/Stone-Arch-Silicon/ASIC_101/actions/runs/47197563907): passed. The exact Markdown Verilog examples compile and simulate; both lesson and downloadable RCA/CLA/carry-select versions pass. All 25 lessons render, including the OR/logical-OR table regression.
- [ALU checks at 267f54b](https://github.com/Stone-Arch-Silicon/ASIC_101/actions/runs/47197563246): passed for RCA, CLA and carry select. Includes lint, Icarus, cocotb, Tiny Tapeout wrapper checks, formal proofs and synthesis.
- Per architecture: 131,072 exhaustive adder vectors, 524,288 exhaustive core vectors, six directed waveform cases, 37 directed wrapper checks and 20,000 randomized wrapper results, including pipeline drain.
- Negative controls deliberately corrupt reset and result data and must produce a failure marker and nonzero simulator exit.
- These CI results are functional/rendering checks. They do not constitute a new hosted physical run, power characterization, or signoff of every adder variant. Historical audit measurements are labeled as audit examples; synthetic teaching examples are labeled illustrative.

The original audit's runtime observations informed the workflow. A future hosted acceptance pass should repeat project creation, simulator selection, VCD collection, template/config merge, the physical run and output export under the then-current Vulkos UI and account plan.

## Tracker coverage

“Corrected” means the instructional/code change is present. “Workaround” means the course route now accounts for the platform limitation; it does not claim that Vulkos itself changed.

| Tracker IDs (inclusive) | Count | Disposition and location |
| --- | ---: | --- |
| G-01–G-09 | 9 | Corrected browser-first procedures/checkpoints across all lessons; Page 2 explains logs, paths, test isolation, markers, evidence, help and retention. Pages 12–25 tie evidence to snapshots/run IDs. External references are optional enrichment. Platform-only limits are listed below. |
| P01-01–P01-05 | 5 | Page 1 defines first-use terms, FPGA/ASIC software distinction, HDL versus RTL, ALU, and illustrative fragments. |
| P02-01–P02-09 | 9 | Page 2 names project/template choices and sequence, file creation, simulator actions/source discovery, autosave, units, quota and storage policy. Pages 12–13 handle the physical reference only once. |
| P03-01–P03-07 | 7 | Page 3 and app.js fix OR table parsing and explain positional conversion, inclusive ranges, literal bases, signed interpretation, x/z and storage versus signals. Renderer regressions cover code pipes and escaped separators. |
| P04-01–P04-07 | 7 | Page 4 uses native Check, a minimal input tree, deliberate-error/restoration steps, consistent declaration syntax and physical-delay context. No local .vvp artifact is required. |
| P05-01–P05-11 | 11 | Page 5 isolates the TB, avoids unreliable unused/extension exclusion, uses basename VCDs, explains native waves and testbench constructs, checks all eight combinations, and supplies a separate Icarus four-state experiment. |
| P06-01–P06-08 | 8 | Page 6 adds nonblocking-assignment/reset traces, logical versus bitwise NOT, full clock period, post-edge observation, expected waveform timing and edge-defined latency. The missed-edge reset pulse is tested. |
| P07-01–P07-08 | 8 | Page 7 explains half/full adders, majority carry, spatial generate, nine carry boundaries, concatenation widths, no-borrow subtraction and signed overflow. The exhaustive test has an exact count, marker and failure exit. |
| P08-01–P08-10 | 10 | Page 8 fixes the operator table and specifies every port/flag, shift behavior, combinational assignment/default behavior, unknown opcodes, edge N→N+1 wrapper latency/reset bubble and hierarchy checking. The reference wrapper comment agrees. |
| P09-01–P09-08 | 8 | Page 9 supplies the wrapper TB and self-checking directed TB, basename waveform, expected cases, explicit core coverage boundary, independent integer-range overflow model, debug signals and source/run record. Downloadable tests match the lessons. |
| P10-01–P10-06 | 6 | Page 10 separates read-now concepts from post-Page-13 analysis, identifies optional .ys scripting, distinguishes generic/mapped data, removes unavailable mandatory outputs, classifies warnings and defines preservation. |
| P11-01–P11-05 | 5 | Page 11 explains cell functions/characterization, a cell's Liberty/LEF/GDS views, slew/load lookup, corner names and external timing assumptions beyond the internal registered path. |
| P12-01–P12-05 | 5 | Page 12 names separate reference/ALU physical projects, one active adder, reference sources, and environment_record.md with explicit NOT EXPOSED entries. |
| P13-01–P13-10 | 10 | Page 13 names the counter template, gives a merge-only JSON block, preserves inherited settings, checks nested overrides, explains geometry/utilization and exact run/analysis actions, selects post timing and distinguishes skipped checks. |
| P14-01–P14-06 | 6 | Page 14 distinguishes partial generic/mapped statistics, sequential-only versus total area, real sequential cells, 31 declared bits versus 30 optimized flops, scope and native/manual evidence. |
| P15-01–P15-05 | 5 | Page 15 derives coordinates/core area, explains wells/body ties and grid snapping, and accepts accurately labeled final geometry when an intermediate floorplan is not exposed. |
| P16-01–P16-05 | 5 | Page 16 explains cell power hookup and ground, works a delta-V example, uses native power-grid/net controls, and records power assumptions or UNKNOWN. |
| P17-01–P17-05 | 5 | Page 17 identifies available stage views, fanout versus load, cell kinds/inspector, conditional heatmaps and separate logical/sequential/physical count scopes. |
| P18-01–P18-06 | 6 | Page 18 defines launch/capture timing and clock-tree vocabulary, works setup/hold with directed skew, separates source from distribution, traces buffered clock nets and makes before/after evidence conditional. |
| P19-01–P19-04 | 4 | Page 19 distinguishes technology-specific layer directions, native connectivity versus GDS geometry, illustrative legal/illegal rules and pre-repair versus final antenna counts. |
| P20-01–P20-08 | 8 | Page 20 gives separate setup/hold formulas, worst-slack versus WNS convention, stage/corner/unit provenance, an annotated path and conditional SPEF evidence. Ambiguous platform rows remain UNKNOWN; see limitations. |
| P21-01–P21-07 | 7 | Page 21 compares like-for-like cell/die area, bounds the frequency estimate, converts power units, separates simulation from activity annotation, and records raw/manual metrics with missing statuses and assumptions. |
| P22-01–P22-05 | 5 | Page 22 inventories check enablement, five evidence statuses and final versus transient counts; explains LVS's reference netlist and macro/harness/package boundary. |
| P23-01–P23-07 | 7 | Page 23 uses the actual available inventory, explains same-extension/different-role files and recognition-only formats, and supplies a stage/evidence timeline with honest unavailable entries and external screenshot storage. |
| P24-01–P24-08 | 8 | Page 24 controls replacement of one active adder, preserves source/config/run snapshots, uses native paths, derives lookahead and its block dependency, explains carry-select cost, and requires fair metrics/version comparisons. |
| P25-01–P25-09 | 9 | Page 25 gives a hosted handoff manifest, snapshot alternative to Git hash, named environment record, separate test results, native GDS inspection, exact browser reproduction and required/conditional evidence. A cohort submission URL still needs organizer input. |
| **Total** | **183** | All IDs are accounted for; platform and organizer dependencies are not mislabeled as repaired services. |

## All 54 command blocks

The required lessons no longer contain shell/Tcl command fences. Maintainer commands in the reference folder remain optional. This table maps every original command-register ID to its replacement.

| Original command IDs (inclusive) | Count | Hosted replacement |
| --- | ---: | --- |
| CMD-04-01–CMD-04-03 | 3 | Create the exercise files and run Tools → Icarus Verilog → Check. No cd, build directory or local executable. |
| CMD-05-01–CMD-05-04 | 4 | Check/Simulate the isolated logic TB; inspect final marker/count; Inspect → Open waves. |
| CMD-06-01–CMD-06-02 | 2 | Simulate the isolated register TB and inspect native waves/expected trace. |
| CMD-07-01 | 1 | Simulate the exhaustive adder TB and retain its 131,072-vector result. |
| CMD-08-01 | 1 | Check the complete hierarchy with one adder; physical DESIGN_NAME and simulation top are separate. |
| CMD-09-01–CMD-09-04 | 4 | Core/directed simulations, native waves, plus exact source/config/run snapshot in place of mandatory Git. The wrapper test is now also required. |
| CMD-10-01–CMD-10-07 | 7 | Read synthesis concepts now; after Page 13 inspect hosted synthesis data/logs, locate relevant top/cell/warning evidence manually, and preserve it. Standalone Yosys scripting is enrichment. |
| CMD-14-01–CMD-14-05 | 5 | Select the intended run, inspect synthesis and mapped netlist/cell data, record counts by stage/scope in a manual evidence table. |
| CMD-15-01–CMD-15-04 | 4 | Native layout geometry; actual exposed stage views if present, otherwise labeled final-state evidence. No OpenROAD GUI/ODB checkpoint is mandatory. |
| CMD-16-01–CMD-16-02 | 2 | Native layout power-grid toggle and supply-net inspection; available PDN report evidence. |
| CMD-17-01–CMD-17-02 | 2 | Native cell inspector/Color by Kind and available placement information; explicit limits for heatmaps/stage snapshots. |
| CMD-18-01–CMD-18-02 | 2 | Native clock connectivity and actual timing reports; only compare pre/post CTS when both are exposed. |
| CMD-19-01–CMD-19-03 | 3 | Native 2D connectivity, 3D GDS geometry and available routing/antenna results. |
| CMD-20-01–CMD-20-03 | 3 | Analysis → Timing/STA with post data and corner/unit labels; raw SPEF/detailed paths only if exposed. |
| CMD-21-01–CMD-21-02 | 2 | Analysis/raw metric file inspection and manual transcription with provenance instead of Python filtering. |
| CMD-22-01–CMD-22-02 | 2 | Check-enable inventory and named final reports; classify PASS/FAIL/NOT RUN/NOT EXPOSED/UNKNOWN. |
| CMD-23-01–CMD-23-04 | 4 | Outputs inventory and stage/evidence manifest; do not require absent ODB states or fabricate chronology. |
| CMD-24-01 | 1 | Replace one active adder (or use isolated projects), verify, preserve the same root config, and run hosted LibreLane for each variant. |
| CMD-25-01–CMD-25-02 | 2 | Exact source/config snapshot with run IDs and seven native browser reproduction steps; Git/desktop tools are optional. |
| **Total** | **54** | No shell entry is required in Vulkos Terminal. |

## Remaining platform and organizer dependencies

| Related IDs | Limit outside this repository | Course treatment |
| --- | --- | --- |
| G-04, P05-01–P05-03 | Icarus source discovery/unused-file handling and competing root TBs | Isolate the current TB; do not promise that moving/renaming files excludes them. Verilator's explicit selector is the alternative, except for four-state experiments. |
| P02-09 | Seed template time heading/format mismatch | Explain simulation units and the ps-to-ns conversion. The hosted seed template itself is not modified here. |
| P12-03, P24-07 | Unexposed/potentially changing hosted tool versions | Record observed versions and NOT EXPOSED values; disclose comparisons that cannot establish equality. |
| P20-06 | Ambiguous timing “path” rows displaying fractional values | Do not call them path counts or diagnose the underlying UI. Record UNKNOWN and ask platform support for the definition/mapping. |
| P16-05, P21-04 | Missing power activity/voltage/corner provenance | No invented activity source; a VCD's existence does not establish its use in the power run. |
| P13-09, P22-01 | Disabled signoff tools/check switches | Record NOT RUN. This edit does not silently enable additional tools or claim foundry signoff. |
| G-06, P13-10, P15-04, P17-01/P17-04, P18-06, P20-07/P20-08, P23-04/P23-05 | Incomplete exports, missing intermediate/detailed views and finite output retention | Conditional artifacts, individual downloads, worked examples and a provenance/availability manifest; final views are never relabeled as earlier stages. |
| P25-09 | Cohort-specific submission destination has not been supplied | Organizers must publish the destination to students. The course gives a reviewable handoff and a course help link without inventing an upload service. |

Course questions can be raised in [ASIC 101 Issues](https://github.com/Stone-Arch-Silicon/ASIC_101/issues) with a minimal non-sensitive example. Platform account/run problems belong with Vulkos support; do not post tokens or private account data.
