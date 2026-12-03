# ASIC 101 reference ALU

This folder holds the reference design that all three ASIC 101 tracks share: the 8-bit ALU from the RTL track, the testbenches and proofs from the Verification track, and the LibreLane configuration from the Physical Design track. The main 25-lesson course uses Vulkos in the browser. The command-line checks here are optional maintainer/reference tooling, not commands to paste into Vulkos Terminal.

Try to write your own version first. Use these files to check your work or to get unstuck.

| Folder | What is in it | Used in |
| --- | --- | --- |
| `rtl/` | `adder8_rca.v`, `adder8_cla.v`, `adder8_csel.v` (three versions of the same `adder8` module), `alu_core.v`, `alu_top.v`, lint waivers | RTL track |
| `tb/` | Verilog testbenches: exhaustive adder/core tests, a six-case waveform test, the 37-check reset/latency wrapper test, and 20,000 randomized wrapper results | Verification track |
| `cocotb/` | Python testbenches with a reference model, constrained-random stimulus and functional coverage | Verification track |
| `formal/` | SymbiYosys proofs, plus one deliberately broken ALU for the counterexample exercise | Verification track |
| `tt/` | Tiny Tapeout wrapper (`tt_um_sasi_alu`) and its test | RTL and PD tracks |
| `pd/` | LibreLane `config.json` and the scripts the reference CI run uses | PD track |

## Run the checks

You need Icarus Verilog, Verilator, Yosys, SymbiYosys with z3, and Python with cocotb. GitHub Actions installs these dependencies for the reference checks. Vulkos students use Tools → Icarus Verilog → Simulate and keep only one testbench active.

```bash
make check              # everything, ripple-carry adder
make check ADDER=cla    # carry-lookahead adder
make check ADDER=csel   # carry-select adder
make sim-alu            # just the exhaustive ALU test
make sim-wave           # six directed cases and alu_wave.vcd
make sim-top            # 37 reset/latency/flag checks
make sim-top-random     # 20,000 results, including the last pipeline result
```

Changes to this folder run `.github/workflows/alu-checks.yml`. The separate `course-checks.yml` workflow extracts the exact Verilog examples from Pages 4–9 and 24, runs all three architectures, checks lesson/download consistency and deliberate failure cases, and tests the Markdown table renderer.

The wrapper samples inputs at edge N and returns their result just after edge N+1 (one clock period); after filling it accepts/returns one transaction per cycle. The first edge after reset emits a reset bubble, and there is no valid/ready handshake. All four output flags are checked during reset.

## Run the physical design flow

For optional local/CI use inside a LibreLane environment:

```bash
cd pd
librelane config.json
```

For Vulkos, start from its current named counter template, merge the Page 13 fields into the root config, and use Tools → LibreLane → Run LibreLane. Do not replace the template configuration with this desktop configuration or its file paths.

`.github/workflows/reference-run.yml` hardens all three adders at several clock periods and publishes the results to the `reference-run` branch. The layout pictures in the PD track come from that run.

## License

The Verilog, Python, Tcl, Makefiles and scripts in this folder are licensed under Apache-2.0. See the repository README for details.
