# Page 12 — Check the hosted ASIC environment in Vulkos

## What you are learning

Before debugging your ALU implementation, establish whether the hosted tool environment can run a known project. No local installation is required.

## 1. Run the named reference project

In **My Work → Create project → Chip project**, choose **Template → 4-bit Binary Counter** and name it `ASIC 101 reference`. This is a separate project from the blank logic/register/ALU simulations. Keep its sources and configuration unchanged.

Review the counter and its testbench. Run **Tools → Icarus Verilog → Check**, then **Simulate**, and inspect the actual checks in the log. A template test without a result marker may display Completed; do not automatically relabel that Passed.

Check your account's compute allowance, then choose **Tools → LibreLane → Run LibreLane**. Do this environment check once; it was not required back on Page 2. Save the reference run ID, date, status, and any failing stage. A working counter establishes a hosted-flow baseline, not ALU correctness.

If the unchanged reference fails, preserve the first useful error and bring it to the course session or platform support. Repeating identical failed runs is not diagnosis.

## 2. Prepare a separate ALU physical project

Create another project from the **same 4-bit Binary Counter template**, named `ASIC 101 ALU physical`. This supplies the supported root configuration. Preserve a copy of its original files, then replace the example design inputs with the verified ALU sources. Page 13 gives exact configuration edits.

| Vulkos destination | Course source |
| --- | --- |
| `src/adder8.v` | Page 7 complete ripple adder |
| `src/alu_core.v` | Page 8 complete core |
| `src/alu_top.v` | Page 8 complete registered wrapper |
| `tb/alu_tb.v` | Page 9 exhaustive core test |
| `tb/alu_wave_tb.v` | Page 9 directed test, selected separately |
| `tb/alu_top_tb.v` | Page 9 wrapper test, selected separately |

For reference-file copying, use the repository's [ripple adder](https://github.com/Stone-Arch-Silicon/ASIC_101/blob/main/files/alu/rtl/adder8_rca.v), [core](https://github.com/Stone-Arch-Silicon/ASIC_101/blob/main/files/alu/rtl/alu_core.v), and [wrapper](https://github.com/Stone-Arch-Silicon/ASIC_101/blob/main/files/alu/rtl/alu_top.v). The course pages contain complete code, so importing GitHub is optional.

Use exactly one `adder8` definition in both simulation and physical design. All three architecture variants define the same module. Do not leave counter testbenches or duplicate adder files active. For Icarus keep only the current testbench; Verilator offers an explicit testbench picker.

## 3. Record the actual environment

The target is `sky130A` with `sky130_fd_sc_hd`. Confirm both in root config, resolved run metadata, and logs. Record versions as reported; do not infer them from a tutorial date or a filename.

Create an external evidence file named `environment_record.md` using this template:

| Field | Value / source |
| --- | --- |
| Course source revision or snapshot | |
| Project and template | |
| Reference run ID, date, status | |
| ALU run ID, date, status | |
| PDK and revision | |
| Standard-cell library and revision | |
| LibreLane version | |
| Yosys version | |
| OpenROAD version | |
| Icarus / Verilator version used for tests | |
| Root config snapshot | |
| Nested PDK/library overrides | |
| Version fields not exposed | |

Look first in the selected run's metadata and tool startup logs. For each absent version write `NOT EXPOSED`; absence is a limitation of exact reproduction, not a license to guess. Keep the open SKY130 exercise separate from any restricted process information.

## 4. Preserve the reference

Download important outputs individually and record their names and run IDs in a manifest. Keep the source/config snapshot, test logs, and environment record outside the generated Outputs area. Check the current retention policy. A run ID alone will not reproduce expired files.

## Checkpoint

- [ ] The unchanged counter reference completed, or the blocking stage/error is recorded.
- [ ] My separate ALU project contains the exact verified source.
- [ ] Only one adder implementation is active.
- [ ] I saved `environment_record.md`, including unavailable version fields.
- [ ] I can identify the selected run independently of the current editor.

Continue to [Page 13](page_13.md).

## References

- [Creating projects](https://www.vulkos.co.uk/docs/projects/managing)
- [Running LibreLane](https://www.vulkos.co.uk/docs/run/running)
- [Run history](https://www.vulkos.co.uk/docs/projects/run-history)
