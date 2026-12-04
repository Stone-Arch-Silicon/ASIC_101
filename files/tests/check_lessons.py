#!/usr/bin/env python3
"""Compile and simulate the exact Verilog fenced blocks students copy."""
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
ALU = ROOT / "files/alu"
PAGES = {n: (ROOT / f"Pages/page_{n}.md").read_text() for n in range(1, 26)}
BLOCKS = {
    n: re.findall(r"^```verilog\n(.*?)^```\s*$", source, re.M | re.S)
    for n, source in PAGES.items()
}


def block(page, module):
    matches = [b for b in BLOCKS[page]
               if re.search(r"\bmodule\s+" + re.escape(module) + r"\b", b)
               and re.search(r"\bendmodule\b", b)]
    assert len(matches) == 1, (page, module, len(matches))
    return matches[0]


def run(top, sources, label, expected="", fail=False, vcd=None):
    with tempfile.TemporaryDirectory(prefix="asic101-") as temporary:
        directory = Path(temporary)
        paths = []
        for i, source in enumerate(sources):
            p = directory / f"source_{i}.v"
            p.write_text(source)
            paths.append(str(p))
        build = subprocess.run(
            ["iverilog", "-g2012", "-s", top, "-o", "test.vvp", *paths],
            cwd=directory, text=True, capture_output=True, timeout=30)
        assert build.returncode == 0, label + "\n" + build.stdout + build.stderr
        sim = subprocess.run(["vvp", "-n", "test.vvp"], cwd=directory,
                             text=True, capture_output=True, timeout=60)
        log = sim.stdout + sim.stderr
        if fail:
            assert sim.returncode != 0 and "VULKOS_RESULT: FAIL" in log, label + "\n" + log
            assert "VULKOS_RESULT: PASS" not in log, label + "\n" + log
        else:
            assert sim.returncode == 0, label + "\n" + log
            assert "VULKOS_RESULT: PASS" in log and "FAIL" not in log, label + "\n" + log
            assert expected in log, label + "\n" + log
            if vcd:
                wave = directory / vcd
                assert wave.is_file() and wave.stat().st_size > 100, label + ": missing VCD"
        print("PASS:", label, flush=True)


for page, source in PAGES.items():
    assert len(re.findall(r"^\s*```", source, re.M)) % 2 == 0, f"Page {page}: unclosed fence"
    assert not re.search(r"^\s*```(?:bash|sh|shell|tcl)\s*$", source, re.M), (
        f"Page {page}: required lessons must use the hosted workflow")
    assert '$dumpfile("build/' not in source, f"Page {page}: uncollectable VCD path"

logic = block(4, "logic_demo")
run("logic_demo_tb", [logic, block(5, "logic_demo_tb")],
    "lesson logic: all 8 combinations", "8 cases", vcd="logic_demo.vcd")
run("four_state_tb", [block(5, "four_state_tb")],
    "lesson four-state experiment", "uninitialized=x undriven=z")
run("register8_tb", [block(6, "register8"), block(6, "register8_tb")],
    "lesson register: synchronous reset and missed pulse", "5 checks")

core, wrapper = block(8, "alu_core"), block(8, "alu_top")
benches = [
    ("adder8_tb", 7, "131072", None),
    ("alu_tb", 9, "524288", None),
    ("alu_wave_tb", 9, "6 directed", "alu_wave.vcd"),
    ("alu_top_tb", 9, "37 reset/latency/flag", "alu_top.vcd"),
]
for top, page, _, _ in benches:
    reference = (ALU / "tb" / (top + ".v")).read_text()
    assert reference.endswith(block(page, top).strip() + "\n"), f"Lesson/reference drift: {top}"

adders = {"rca": block(7, "adder8")}
alternatives = [b for b in BLOCKS[24] if re.search(r"\bmodule\s+adder8\b", b)]
assert len(alternatives) == 2
adders.update(cla=alternatives[0], csel=alternatives[1])
for variant, adder in adders.items():
    for top, page, expected, vcd in benches:
        run(top, [adder, core, wrapper, block(page, top)],
            f"lesson {variant}: {top}", expected, vcd=vcd)
    reference_rtl = [(ALU / "rtl" / file).read_text()
                     for file in (f"adder8_{variant}.v", "alu_core.v", "alu_top.v")]
    for top, _, expected, vcd in benches:
        run(top, reference_rtl + [(ALU / "tb" / (top + ".v")).read_text()],
            f"download {variant}: {top}", expected, vcd=vcd)
    run("alu_top_random_tb",
        reference_rtl + [(ALU / "tb/alu_top_random_tb.v").read_text()],
        f"download {variant}: randomized wrapper with final drain", "20000 randomized")

# Verify that a real defect cannot be hidden behind a successful process/badge.
bad_reset, replacements = re.subn(r"zero\s*<=\s*1'b1;", "zero <= 1'b0;", wrapper, count=1)
assert replacements == 1
run("alu_top_tb", [adders["rca"], core, bad_reset, block(9, "alu_top_tb")],
    "negative control: broken reset is rejected", fail=True)
bad_core = re.sub(r"\bmodule\s+alu_core\b", "module alu_core_good", core, count=1)
bad_core += """
module alu_core (
  input wire [7:0] a, b, input wire [2:0] op,
  output wire [7:0] y, output wire carry, overflow, zero, negative
);
  wire [7:0] correct_y;
  alu_core_good original (.a(a), .b(b), .op(op), .y(correct_y),
    .carry(carry), .overflow(overflow), .zero(zero), .negative(negative));
  assign y = correct_y ^ 8'h01;
endmodule
"""
run("alu_wave_tb", [adders["rca"], bad_core, block(9, "alu_wave_tb")],
    "negative control: wrong data is rejected", fail=True)
print("PASS: all lesson/reference simulations and negative controls")
