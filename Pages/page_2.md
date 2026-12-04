# Page 2 — Start ASIC 101 in Vulkos

## Your browser is the lab

Use [Vulkos](https://www.vulkos.co.uk/) for ASIC 101. A browser and an account are enough; Linux, WSL, Git, Nix, a local PDK, GTKWave, and OpenROAD are not course prerequisites. Vulkos hosts the tools; you still choose the design and explain its results.

The **Terminal is a log viewer**, not a shell. Do not type installation, filesystem, simulator, Tcl, or Yosys commands into it. Each lesson gives the browser operation that replaces those commands. Desktop tools are optional enrichment.

## 1. Create the right projects

From **My Work → Create project → Chip project**, choose **Blank** and name it `ASIC 101 logic`. This is for Pages 4–5. It should contain only the exercise's RTL and its one testbench. Page 6 uses another blank project, and Pages 7–9 build the ALU project.

For physical design on Page 12, create a separate **Template → 4-bit Binary Counter** project named `ASIC 101 reference`. Keep the template unchanged for the environment check. Do not copy its counter testbench into a logic or ALU exercise. You do not need to run a physical build now.

If labels have changed, use the [official project guide](https://www.vulkos.co.uk/docs/projects/managing). Do not choose a different template silently: record which template you used.

## 2. Create and preserve files

Choose **File → New file**, enter a full path such as `src/logic_demo.v`, and paste the complete source from the lesson. The slash creates the folder hierarchy. The new-file control beside **Inputs** is another entry point.

| Location | Purpose |
| --- | --- |
| Inputs: `src/` | Synthesizable Verilog modules |
| Inputs: `tb/` | Simulation testbenches |
| Inputs: root `config.json` | LibreLane source list, design top, clock and physical settings |
| Outputs / run history | Generated results belonging to a particular run |
| Your saved evidence folder | Downloaded source snapshots, logs, reports and screenshots |

The editor autosaves. Before running, switch files and reopen the edited file to confirm the intended text is present. Outputs are generated, read-only evidence: never copy a synthesized netlist into Inputs alongside the RTL that defines the same module.

The repository's reference source is stored under `files/alu/rtl/`; when creating a Vulkos project, use the `src/` destination specified in the lesson. Reference location and project destination are different things.

![Official Vulkos workspace example](https://www.vulkos.co.uk/images/Landing/IDE.webp)

*Official Vulkos UI example, not an ASIC 101 result. Panels can differ from your project.*

## 3. Compile, simulate, and read the outcome

| Goal | Browser action | What success establishes |
| --- | --- | --- |
| Check Verilog syntax/elaboration | **Tools → Icarus Verilog → Check** | Sources can compile; functionality is untested. |
| Run a four-state testbench | **Tools → Icarus Verilog → Simulate** | Read the checks and final result marker in its log. |
| Run a selected two-state testbench | **Tools → Verilator → Simulate**, then select the testbench | Inspect the log for the chosen testbench. |
| View a waveform | After simulation, **Inspect → Open waves** | A VCD was collected; it is not proof of correct behavior. |
| Implement physical hardware | Page 13: **Tools → LibreLane → Run LibreLane** | A flow ran; check its stages, reports, and skipped checks separately. |

A testbench is the simulation top; the DUT is the circuit instantiated inside it. `DESIGN_NAME` and `VERILOG_FILES` in `config.json` configure LibreLane, not reliable testbench isolation for Icarus.

**Icarus can run all testbench roots in the project.** Another testbench's `$finish` can end your run early. Moving old tests into `unused/`, renaming them to `.v.txt`, or editing the physical source list did not reliably exclude them in the course audit. Use a separate blank project with only the current testbench, or Verilator's explicit testbench picker. Preserve old tests outside the active project rather than assuming a folder excludes them. Use Icarus for the `x/z` experiment; Verilator's two-state behavior is unsuitable for that lesson.

Our self-checking tests print `VULKOS_RESULT: PASS` only after every check finishes. On error they print `VULKOS_RESULT: FAIL` and call `$fatal`. A **Completed** badge without a result marker only says the process ended. Look for the expected check count and passing marker, and investigate any failure marker even if another test prints PASS.

Waveform dumps use a basename, such as `logic_demo.vcd`. A nested `build/...` path failed to produce a collected waveform in the audit. `1ns/1ps` means nanosecond simulation units with picosecond precision: 5000 ps is 5 ns.

## 4. Follow the sequence

Pages 3–4 introduce logic and syntax. Pages 5–6 teach testbenches and registers. Pages 7–9 build and verify an adder, ALU core, and registered wrapper. Pages 10–11 explain synthesis and cells; read their concepts now and inspect real outputs after Pages 12–13. Pages 14–25 analyze the saved physical run, compare variants, and prepare a handoff.

Use short directed simulations for waveforms. The exhaustive ALU test has 524,288 vectors and deliberately avoids a VCD. The hosted verification service documents a timeout and waveform-size limit; do not interpret a timeout or missing final marker as a pass.

## 5. Keep an engineering record

For every milestone save exact input files, testbench name, expected and actual check count, result log, date, and available run ID. A current editor view can differ from the inputs of an older run. Identify the source snapshot used by the evidence.

Before a physical run, inspect your account's usage/compute panel. Queue and execution times vary; small builds may take several minutes. The course does not require a paid plan. If quota blocks a run, preserve verified RTL and complete the conceptual examples while arranging course access.

Download important Outputs individually and keep a manifest. Do not assume a whole-project archive button exists. Preserve sources separately from generated outputs. Check the current [storage policy](https://www.vulkos.co.uk/docs/projects/storage) and your account plan; retention can expire, and output retention differs from source persistence.

For course help, use [ASIC 101 Issues](https://github.com/Stone-Arch-Silicon/ASIC_101/issues) or a Stone Arch Silicon course session. Include the page number, exact action, testbench and a minimal non-sensitive reproduction; share full source/config/run evidence with the organizer through the course’s designated channel. For platform errors use Vulkos support and the run ID. Do not send passwords or account tokens. An unavailable optional viewer does not block learning: later lessons provide worked examples and explicitly allow `NOT EXPOSED` evidence.

## Checkpoint

- [ ] I created a blank logic project and can create `src/logic_demo.v`.
- [ ] I can reopen a file and confirm autosave.
- [ ] I know the difference between Check, Simulate, and Run LibreLane.
- [ ] I know how to keep unrelated testbenches out of a simulation.
- [ ] I have a place to preserve source and evidence independently of run retention.

## References

- [Files and workspace](https://www.vulkos.co.uk/docs/ide/files)
- [Verification and waveforms](https://www.vulkos.co.uk/docs/ide/testbench)
- [Creating projects](https://www.vulkos.co.uk/docs/projects/managing)
- [Running LibreLane](https://www.vulkos.co.uk/docs/run/running)
