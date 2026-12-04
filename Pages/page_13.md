# Page 13 — Run your ALU from RTL to GDS in Vulkos

## What you are learning

Make one complete baseline implementation of your verified ALU. Do not optimize yet. LibreLane still coordinates synthesis, placement, routing and checks; Vulkos supplies the hosted workspace and runner.

## 1. Verify the exact source

Open the separate `ASIC 101 ALU physical` project from Page 12. Verify its exact source with the adder, exhaustive core, directed, and wrapper tests from Pages 7–9, selecting one testbench at a time. Preserve the passing summaries and markers. A counter template test or Completed badge does not substitute for these checks.

Keep `adder8.v`, `alu_core.v` and `alu_top.v` under `src/`. Keep testbenches under `tb/`; never put them in `VERILOG_FILES`. Select only one adder implementation.

## 2. Edit the project configuration

Open root `config.json` inherited from the **4-bit Binary Counter** template. Save the original configuration. **Merge the following keys into that file; this is not a complete replacement config.** Replace the old DESIGN_NAME, VERILOG_FILES, clock and geometry values with these values, preserving unlisted template fields. Remove the counter from the source list.

Search the whole config for each changed key, including nested `pdk::...` and `scl::...` overrides; align or remove stale overrides that would replace your intended values. Do not leave duplicate JSON keys. After launch, check the resolved values in run metadata/logs. A template mentioning Tiny Tapeout does not make this custom ALU a qualified Tiny Tapeout submission.

```json
{
  "DESIGN_NAME": "alu_top",

  "VERILOG_FILES": [
    "dir::src/adder8.v",
    "dir::src/alu_core.v",
    "dir::src/alu_top.v"
  ],

  "CLOCK_PORT": "clk",
  "CLOCK_PERIOD": 10.0,

  "PDK": "sky130A",
  "STD_CELL_LIBRARY": "sky130_fd_sc_hd",

  "FP_SIZING": "absolute",
  "DIE_AREA": [0, 0, 150, 150],
  "CORE_AREA": [10, 10, 140, 140],

  "FP_CORE_UTIL": 35,
  "PL_TARGET_DENSITY_PCT": 45
}
```

## 3. Understand the settings

| Field | Why it matters |
| --- | --- |
| `DESIGN_NAME` | Must match the top-level module `alu_top` exactly |
| `VERILOG_FILES` | Explicit list of synthesizable files; `dir::` resolves relative to `config.json` |
| `CLOCK_PORT` | Uses the wrapper's real `clk` input |
| `CLOCK_PERIOD` | 10 ns is a 100 MHz target, not a measured achievement |
| `PDK` / `STD_CELL_LIBRARY` | Select the process and standard-cell library |
| `DIE_AREA` / `CORE_AREA` | Outer block and inner placement region, in micrometers |
| `FP_CORE_UTIL` / `PL_TARGET_DENSITY_PCT` | Density settings; interpret them with the chosen sizing mode |

The coordinate arrays are `[x_min, y_min, x_max, y_max]` in µm, not width/height pairs. The die is 150 × 150 µm; the core is (140-10) × (140-10) = 130 × 130 µm. Keep the JSON arrays shown rather than converting them into an unverified string format.

With absolute sizing, geometry is fixed. `FP_CORE_UTIL=35` does not shrink this explicit die to achieve 35% utilization. Placement target density influences how cells spread within available placement space and is not the same metric as measured final utilization. The roomy baseline favors inspection over compactness; use identical settings for variant comparisons.

## 4. Start the physical run

Check your remaining compute allowance. Save the exact configuration and source you intend to build, then choose **Tools → LibreLane → Run LibreLane**.

Watch the stage status and terminal logs. A failed stage needs diagnosis, not repeated identical runs. Record the first actionable error, fix it, verify again if RTL changed, and start a new run.

You do not need a local `librelane` command or Nix shell.

## 5. Inspect one completed run

Select the completed ALU run in run history, then **Inspect → Open analysis**. Check its run ID against your saved inputs. Inspect:

- Synthesis and area: identify generic, partly mapped, or fully mapped statistics; save the stage and scope.
- Timing: choose the **post** data file/stage for the final routed result; record setup and hold separately, with units and their worst corners.
- Power: estimates and their assumptions.
- Signoff: available DRC and LVS results and unresolved checks.

Use **Inspect → 2D interactive layout** for native layout connectivity and **Open 3D GDS** for geometry when offered. Older runs may expose only a subset; record that limitation. A successful build or an attractive layout does not establish functional correctness or complete tapeout readiness.

Audit the inherited check switches. For example, `RUN_KLAYOUT_DRC=0` and `RUN_KLAYOUT_XOR=0` mean those checks were **NOT RUN**, even if the overall flow completes. Other tools may run different checks; name the tool and report. Use PASS, FAIL, NOT RUN, NOT EXPOSED, or UNKNOWN as explained on Page 22. Never turn an absent report into a zero-error result.

### Recognize the results screens

![Vulkos LibreLane run analysis with timing metrics across process corners](https://www.vulkos.co.uk/images/Landing/Analysis.webp)

*Timing analysis: select a stage on the left, then read its metrics across corners. Values shown belong to Vulkos's published example, not the course ALU.* [View full-size screenshot](https://www.vulkos.co.uk/images/Landing/Analysis.webp) · [Source: Vulkos](https://www.vulkos.co.uk/)

![Vulkos GDS viewer showing an example adder layout and the layer visibility controls](https://www.vulkos.co.uk/images/Landing/GDS.webp)

*GDS viewer: inspect the layout and toggle layers with the controls on the right. This is Vulkos's example adder; your ALU layout will differ.* [View full-size screenshot](https://www.vulkos.co.uk/images/Landing/GDS.webp) · [Source: Vulkos](https://www.vulkos.co.uk/)

## 6. Save your baseline evidence

Preserve the exact RTL, `config.json`, verification log, run identifier/date, available environment versions, metrics and signoff results. Save layout screenshots and download important outputs offered by the platform before retention expires.

If an intermediate ODB/DEF, a detailed report, or an interactive OpenROAD feature is not exposed, mark it unavailable in this hosted run. Use the worked examples on subsequent pages to finish the conceptual explanation; optional desktop inspection may add evidence but is not required for the browser route. Do not claim a screenshot of final GDS represents an intermediate stage.

## Checkpoint

- [ ] Verification passed for the exact sources used in the run.
- [ ] `DESIGN_NAME`, source paths and clock settings match the RTL.
- [ ] The run completed, or its blocking failure is documented.
- [ ] I can reopen the run and locate Analysis and its layout.
- [ ] I recorded actual timing/signoff status, including failures.
- [ ] I saved source, configuration and baseline evidence.

Continue to [Page 14](page_14.md) to interpret the synthesis result.

## References

- [Vulkos configuration](https://www.vulkos.co.uk/docs/config/librelane)
- [Vulkos run workflow](https://www.vulkos.co.uk/docs/run/running)
- [Vulkos Analysis](https://www.vulkos.co.uk/docs/analysis/overview)
- [Vulkos layout viewer](https://www.vulkos.co.uk/docs/viewers/gds)
  
