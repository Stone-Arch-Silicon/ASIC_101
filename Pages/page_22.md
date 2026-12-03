# Page 22 — Signoff checks: DRC, LVS, antenna, and “is this layout actually legal?”

## What you are learning

A beautiful GDS screenshot proves almost nothing by itself.

Before a layout is considered healthy, multiple different verification checks must answer different questions.

This page introduces the major physical signoff concepts you will encounter in the open-source flow.

## 1. One check cannot prove everything

Consider these questions:

```text
Does the geometry obey manufacturing rules?
Does the extracted connectivity match the intended circuit?
Does the design meet timing?
Are there antenna problems?
Did layout generation preserve the intended shapes?
```

These are different questions.

They require different checks.

## 2. DRC — Design Rule Checking

DRC asks:

```text
Is the physical geometry legal according to the process rules?
```

Examples of rules include:

```text
minimum metal width
minimum metal spacing
minimum area
via enclosure
layer overlap requirements
well/diffusion relationships
```

A DRC violation is not a logic error.

It is a **physical/manufacturing-rule error**.

## 3. Why foundries have design rules

Lithography and fabrication are physical processes with limits.

If two metal lines are too close, fabrication may not reliably produce the intended separation.

If a via is not properly enclosed, it may not connect reliably.

Design rules encode constraints required for manufacturability and reliability.

## 4. LVS — Layout Versus Schematic

LVS asks:

```text
Does the circuit extracted from the layout match the intended netlist/schematic connectivity?
```

Imagine a layout where two signals accidentally short together.

The geometry could theoretically satisfy local width/spacing rules yet still implement the wrong circuit.

LVS checks electrical connectivity, not merely geometric legality. A matching layout can still implement incorrect RTL: LVS compares against its reference netlist, so it does not replace the functional tests from Page 9.

## 5. DRC-clean does not imply LVS-clean

This distinction is important enough to state directly:

```text
DRC asks: is the geometry legal?
LVS asks: is the connectivity correct?
```

Passing one does not prove the other.

## 6. Antenna checks

As introduced on Page 19, antenna checks protect against fabrication-time charge accumulation that can damage sensitive gate oxides.

A routed design can therefore be logically correct and DRC-clean but still have antenna violations.

## 7. XOR / layout consistency checks

Some flows compare two layout representations geometrically using XOR-style checks.

The basic idea is:

```text
layout A XOR layout B
```

If the geometry is identical, the difference should be empty.

This can help verify that different stream-out paths or representations agree.

## 8. Timing is also part of signoff thinking

A design can be:

```text
DRC-clean
LVS-clean
```

and still fail timing.

That means the silicon geometry may be legal and electrically connected correctly but not meet the required clock performance.

Signoff is multi-dimensional.

## 9. Establish which checks actually ran

Inspect root config, resolved run configuration, and stage logs for each checker. In the audit template, `RUN_KLAYOUT_DRC=0` and `RUN_KLAYOUT_XOR=0` disabled those two checks. Record **NOT RUN** for those tools, even when the flow reports completion.

A different tool may run DRC; name it separately with its rule deck and report. A general “LVS OK” badge is a summary with limited detail, not proof that every other check ran. Preserve the original label and the detailed report when exposed.

## 10. Separate initial, repaired, and final counts

Use the log/report viewer's search for violation, mismatch, error, fail, or unmatched. Read surrounding text and stage names.

Illustrative progression: routing detects 12 violations, repair removes 10, a later iteration removes 2, and the final checker reports 0. The historical 12 is not a final failure; “repaired 12” without a final check is not proof of zero remaining. Preserve the final report and scope.

Similarly, an error word in a tool diagnostic can differ from a failed check. Record the actual final status, not a keyword count.

## 11. Use explicit status categories

| Status | Meaning |
| --- | --- |
| PASS | The named check ran and its available result satisfies the stated criterion. |
| FAIL | The named check ran and reported an unresolved violation/mismatch. |
| NOT RUN | Configuration or stage evidence establishes it was disabled/skipped. |
| NOT EXPOSED | The platform does not expose enough result evidence to establish the outcome. |
| UNKNOWN | Conflicting, ambiguous, or incomplete information still needs investigation. |

Report check name, tool/deck, run, stage, count or exact status label, artifact, and limits. Never equate missing evidence with zero violations.

## 12. What should you do if a check fails?

Do **not** write:

```text
it probably doesn't matter
```

Instead classify it.

For each unresolved issue, record:

```text
check name
count/status
source report
likely cause if known
whether the issue blocks completion
what you tried
what remains unresolved
```

That is professional engineering behavior.

## 13. “A GDS file exists” is not a signoff statement

A flow can often generate layout output even if warnings or violations exist.

Therefore:

```text
GDS generated
```

is not equivalent to:

```text
design is tapeout-ready
```

## 14. A hardened macro is not automatically a standalone chip

Your `alu_top` layout is a digital macro/block.

A complete standalone chip typically also needs integration components such as:

```text
pad cells or bumps
ESD protection
power/ground pads
top-level power planning
clock/reset entry
package connectivity
I/O voltage domains
foundry/shuttle-specific checks
```

The ALU macro sits inside a larger chip/harness that supplies clock/reset, power, I/O adaptation and pad/ESD structures; package connections then link that chip to a board. Macro pins are not package pins. Each integration level adds requirements.

ASIC 101 is teaching the RTL-to-hardened-macro flow.

That is already a major milestone.

Do not oversell it as packaged, fabricated, or measured silicon.

## 15. Create a signoff summary

Create:

```text
reports/signoff_summary.md
```

with:

```markdown
# Signoff summary

| Check | Status | Evidence/report | Notes |
|---|---|---|---|
| RTL core and wrapper verification | | | exact source snapshot |
| Setup timing | | | |
| Hold timing | | | |
| Detailed-routing violations | | | |
| DRC | | | |
| LVS | | | |
| Antenna | | | |
| KLayout DRC | | | enabled/disabled; deck |
| KLayout XOR | | | enabled/disabled |
| Other flow checks | | | |
```

Use the five status categories above. If evidence is ambiguous, write:

```text
UNKNOWN — needs investigation
```

Unknown is better than false confidence.

## Checkpoint

- [ ] you can explain DRC
- [ ] you can explain LVS
- [ ] you understand why DRC and LVS are independent
- [ ] you can explain antenna checks at a high level
- [ ] you understand why timing is a separate signoff dimension
- [ ] you found verification-related stages/reports
- [ ] you created a signoff summary
- [ ] you explicitly documented unresolved issues

## References

- LibreLane newcomers/signoff overview: https://librelane.readthedocs.io/en/stable/getting_started/newcomers/
- Magic: http://opencircuitdesign.com/magic/
- Netgen: http://opencircuitdesign.com/netgen/
- KLayout: https://www.klayout.de/
