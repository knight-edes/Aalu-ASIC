# Aalu-ASIC — Physical Design Branch History and Hardware Release Decision

**Status:** GDS #3 selected as the hardware release baseline  
**Decision date:** 25 December 2026  
**Target:** IHP SG13CMOS5L, 8 × 4 Tiny Tapeout tiles, 60 MHz  
**Top module:** `tt_um_aalu`

## 1. Purpose

This document records the physical design development of Aalu-ASIC, explains the purpose of each implementation branch, and documents why the third GDS attempt was selected for release after five implementation experiments.

The objective was to retain the complete dual-engine protocol emulator while achieving a passing Tiny Tapeout physical implementation at 60 MHz. Subsequent experiments investigated electrical transition-time and fanout violations without changing the verified production RTL.

GDS attempt numbers refer to implementation runs, not ISA versions or changes to the number of execution engines.

## 2. Branch overview

| Branch / reference | GDS attempt | Purpose | Outcome / policy |
| --- | --- | --- | --- |
| `main` (original physical implementation baseline, `b738575`) | #1 | Initial RTL-to-GDS integration and timing assessment | Historical baseline; not the selected fabrication revision |
| `physical/timing-closure-v1` (`224e63b`, recorded short SHA) | #2 | Reduce congestion and improve placement and routing timing repair | Routing improved; setup timing failed |
| `physical/timing-closure-v2` | #3 | Remove the direct reset/enable bypass into core reset distribution | Passed GDS, precheck and functional gate-level simulation; selected |
| `physical/electrical-closure-v1` | #4 | Tighten fanout and slew repair; enforce electrical checks across all corners | Slew improved substantially; setup timing and slew checks failed |
| `physical/electrical-closure-v2` | #5 | Restore baseline fanout target while retaining stronger slew repair | Setup and hold passed; stricter slew criterion remained unsatisfied |
| `release/hardware-v1.0` (proposed release reference) | #3 | Preserve the exact successful hardware revision | Should point to the GDS #3 commit below, if created |

The branch names reflect the development history and proposed release naming. They are not a live inventory of remote branches. Branches can move as commits are added; the immutable commit and workflow references are the authoritative way to identify a build. The current contents of `main` are not assumed to equal its original physical baseline.

### Logical development lineage

```mermaid
flowchart TD
    A["GDS #1: initial implementation"] --> B["GDS #2: timing-closure-v1"]
    B --> C["GDS #3: timing-closure-v2"]
    C --> D["GDS #4: electrical-closure-v1"]
    D --> E["GDS #5: electrical-closure-v2"]
    C --> F["Selected hardware release: GDS #3"]
```

This diagram represents the sequence of experiments, not a verified Git commit graph.

## 3. Development history

### GDS #1 — Initial physical implementation

The initial implementation integrated the verified Aalu RTL with the Tiny Tapeout hardening workflow. It targeted a 16.667 ns clock period (60 MHz).

The build completed placement and routing but failed slow-corner setup timing. The reported critical paths included execution and instruction-fetch logic, as well as reset-related paths. Global routing also reported substantial congestion.

Key recorded results:

- Worst setup slack: −5.232 ns.
- Total negative setup slack: −94.802 ns.
- Setup-violating endpoints: 32.
- Worst-corner estimated Fmax: 45.67 MHz.
- Global routing overflow: 2,554.

The implementation demonstrated feasibility of the floorplan but was not suitable as the final 60 MHz baseline.

### GDS #2 — Placement and timing closure experiment

**Branch:** `physical/timing-closure-v1`

This experiment focused on physical configuration changes rather than reducing hardware resources. The recorded changes included reducing the placement density target from 60% to 45%, enabling timing-driven placement, and enabling post-global-routing design and timing repair.

The resulting baseline configuration used a placement setup repair margin of 1.0 ns and a post-global-routing setup repair margin of 0.5 ns.

Global routing overflow fell to zero, routed wire length decreased, and slow-corner setup slack improved. Nevertheless, setup timing still failed. The remaining reported violations were dominated by paths launched from the external `rst_n` and `ena` ports into synchronous core logic.

Key recorded results:

- Worst setup slack: −4.199 ns.
- Setup TNS: −33.677 ns.
- Setup-violating endpoints: 61.
- Worst-corner estimated Fmax: 51.72 MHz.
- Global routing overflow: 0.

The improvement cannot be attributed to placement density alone because multiple implementation settings changed together.

### GDS #3 — Reset architecture optimization

**Branch:** `physical/timing-closure-v2`  
**Selected commit:** `a9d475e4ed95be92d41dab82fc9ac886f93c7532`  
**Workflow:** [Successful GDS run 51538381600](https://github.com/knight-edes/Aalu-ASIC/actions/runs/51538381600)

The successful implementation retained the physical configuration established in GDS #2 and modified the reset and enable distribution in `src/tt_um_aalu.v`.

Previous implementation:

```verilog
wire rst = !run_request | reset_pipe[1];
wire io_enable = !rst;
```

Selected implementation:

```verilog
wire rst = reset_pipe[1];
wire io_enable = !rst & run_request;
```

Here, `run_request = ena & rst_n`. The two-stage reset synchronizer captures an asserted reset or deselection asynchronously and releases reset after two rising clock edges. The direct external control bypass into the core reset equation was removed; the external request continues to gate physical outputs.

This preserves the intended reset and output safety policy while removing the problematic direct combinational bypass into core reset distribution. Asynchronous assertion still requires reset-domain crossing and physical timing consideration. RTL simulation cannot establish the fabricated circuit's minimum reset pulse width or metastability behavior.

The production RTL was subjected to the project's wrapper simulation and formal verification workflow. Dedicated reset tests were developed for stopped-clock reset and deselection, phase-swept pulses, and overlapping controls. The release evidence includes a passing functional gate-level smoke test; this is not an SDF-annotated timing simulation.

GDS #3 is the first build in this sequence to complete the configured hardening flow, official Tiny Tapeout precheck and functional gate-level simulation at the intended clock target.

### GDS #4 — Aggressive electrical repair

**Branch:** `physical/electrical-closure-v1`

Although GDS #3 passed the configured flow, its timing reports contained 51 maximum-slew pin violations at the slow corner and five fanout violations per analyzed corner. GDS #4 investigated whether these could be eliminated without modifying production RTL.

The experiment:

- Tightened the design-wide maximum fanout target from 10 to 8.
- Increased early design-repair slew margin from 20% to 30%.
- Increased post-global-routing slew margin from 10% to 25%.
- Enabled maximum-slew and maximum-capacitance checker enforcement at all analyzed corners.

The slew violations dropped from 51 to nine reported pins, but setup timing regressed to −0.514 ns. Five setup endpoints failed, and the recorded critical paths launched from the reset synchronizer into engine instruction-control logic. Fanout violations increased from five to seven.

The final implementation therefore failed the selected acceptance criteria. Tighter electrical constraints do not necessarily improve timing: changes to buffer insertion, gate sizing, placement and routing can alter setup and hold paths across the design.

### GDS #5 — Refined electrical repair

**Branch:** `physical/electrical-closure-v2`

This experiment restored the design-wide maximum fanout target to 10 while retaining the stronger 30% and 25% slew repair margins and all-corner electrical enforcement.

The recovered source configuration confirms these values. The wrapper RTL matches the selected GDS #3 wrapper byte for byte.

According to the recorded run results, GDS #5 restored positive setup and hold slack at 60 MHz, reduced slew violations to 24, and returned the fanout violation count to five. However, the stricter maximum-slew acceptance criterion was still not met. The run did not establish a complete passing precheck and gate-level verification result for this alternative layout.

This experiment is retained for future investigation rather than adopted as the release baseline.

## 4. Physical configuration comparison

The table lists effective configuration values, including inherited flow defaults. Not every default appears explicitly in the checked-in `src/config.json`.

| Parameter | GDS #2 / #3 | GDS #4 | GDS #5 |
| --- | ---: | ---: | ---: |
| `CLOCK_PERIOD` (ns) | 16.6666666667 | 16.6666666667 | 16.6666666667 |
| `PL_TARGET_DENSITY_PCT` | 45 | 45 | 45 |
| `PL_TIMING_DRIVEN` | `true` | `true` | `true` |
| `PL_RESIZER_SETUP_SLACK_MARGIN` (ns) | 1.0 | 1.0 | 1.0 |
| `PL_RESIZER_HOLD_SLACK_MARGIN` (ns) | 0.10 | 0.10 | 0.10 |
| `RUN_POST_GRT_DESIGN_REPAIR` | `true` | `true` | `true` |
| `RUN_POST_GRT_RESIZER_TIMING` | `true` | `true` | `true` |
| `GRT_RESIZER_SETUP_SLACK_MARGIN` (ns) | 0.5 | 0.5 | 0.5 |
| `GRT_RESIZER_HOLD_SLACK_MARGIN` (ns) | 0.05 | 0.05 | 0.05 |
| `MAX_FANOUT_CONSTRAINT` | 10 | 8 | 10 |
| `DESIGN_REPAIR_MAX_SLEW_PCT` | 20 | 30 | 30 |
| `GRT_DESIGN_REPAIR_MAX_SLEW_PCT` | 10 | 25 | 25 |
| `MAX_SLEW_VIOLATION_CORNERS` | `[""]` | `["*"]` | `["*"]` |
| `MAX_CAP_VIOLATION_CORNERS` | `[""]` | `["*"]` | `["*"]` |

The repair margins encourage earlier repair of electrical loading and transition-time problems. The wildcard checker settings enforce the final acceptance criteria across all named timing corners; they do not themselves repair the physical design. The selected GDS #3 checker configuration still reports violations but does not enforce them as build failures at the named corners.

## 5. Comparison of implementation results

| Metric | GDS #1 | GDS #2 | GDS #3 | GDS #4 | GDS #5 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Target clock (MHz) | 60 | 60 | 60 | 60 | 60 |
| Worst setup slack (ns) | −5.232 | −4.199 | **+0.0922** | −0.514 | +0.0836 |
| Setup TNS (ns) | −94.802 | −33.677 | **0** | −1.689 | 0 |
| Setup violations | 32 | 61 | **0** | 5 | 0 |
| Worst hold slack (ns) | +0.012 | +0.107 | **+0.107** | +0.109 | +0.106 |
| Hold violations | 0 | 0 | **0** | 0 | 0 |
| Estimated worst-corner Fmax (MHz) | 45.67 | 51.72 | **60.33** | 58.21 | 60.30 |
| Global routing overflow | 2,554 | 0 | **0** | 0 | 0 |
| Maximum slew violations (pins) | 57 | 9 | 51 | 9 | 24 |
| Maximum fanout violations | — | — | 5 | 7 | 5 |
| Maximum capacitance violations | 48 | 0 | **0** | 0 | 0 |
| Detailed routing violations | 0 | 0 | **0** | 0 | 0 |
| Magic DRC / LVS | Pass | Pass | **Pass** | Pass | Pass |
| Official precheck | Not reached | Not reached | **Pass** | Not established | Not established |
| Functional gate-level simulation | Not reached | Not reached | **Pass** | Not established | Not established |
| Configured hardening flow | Fail | Fail | **Pass** | Fail | Fail |

Positive worst slack indicates timing closure for the analyzed constraints. Fmax is an STA estimate, not a measured silicon operating frequency. Slew counts refer to reported violating pins, not necessarily unique nets, and fanout counts should not be summed across corners. A dash indicates a metric not established in the recorded comparison.

GDS #3 values were cross-checked against its preserved submission metrics in preparing this document. Other attempt results are historical values from the project run reviews; consult the corresponding original archives before using them as independently verified measurements.

## 6. Selected hardware baseline: GDS #3

| PVT corner | Setup slack (ns) | Hold slack (ns) | Estimated Fmax (MHz) | Slew violations | Fanout violations |
| --- | ---: | ---: | ---: | ---: | ---: |
| Fast, 1.32 V, −40°C | +8.8918 | +0.1070 | 146.00 | 0 | 5 |
| Typical, 1.20 V, 25°C | +6.2394 | +0.2845 | 95.90 | 0 | 5 |
| Slow, 1.08 V, 125°C | +0.0922 | +0.6031 | 60.33 | 51 | 5 |

Maximum capacitance violations are zero at all three corners. The selected implementation reports zero detailed routing errors, Magic DRC errors, LVS errors and antenna-violating nets/pins. The preserved precheck XML records ten passing checks, and the gate-level results XML records a passing `gate_smoke` test.

### Release decision

GDS #3 is selected because it has a complete passing configured physical implementation, official precheck and functional gate-level test result at 60 MHz. GDS #4 reduced electrical violations but failed setup timing. GDS #5 recovered timing and reduced slew violations but did not pass its stricter electrical acceptance policy or establish the remaining verification results.

The decision prioritizes a reproducible, verified baseline and allows remaining work on the assembler, host SDK, Aalu-LINK and protocol demonstrations to proceed against a stable ISA and register map.

This is **not a claim of complete electrical sign-off**. The retained slew and fanout violations and the narrow slow-corner setup margin of about 92 ps are known limitations. Excessive slew can affect timing model accuracy and circuit behavior; a passing workflow does not demonstrate that all residual electrical risks are harmless. Silicon performance remains unmeasured. Additional CDC/RDC, interface timing and electrical optimization may be investigated independently of the frozen release.

## 7. Repository and release policy

- Keep the successful GDS #3 commit and associated artifacts immutable.
- Preserve the unsuccessful optimization branches for traceability. Do not merge their experimental hardware configuration into the selected release.
- Use `main` for project documentation, software development and reviewed changes. Ensure that any hardware promoted to `main` matches the selected release rather than merely assuming that adding this document restores the hardware.
- Keep the production RTL, physical configuration, pinout and frozen RTL hash manifest aligned with the selected commit.
- Re-run the appropriate verification and physical flow if production hardware changes.
- Defer further GDS attempts unless justified by a concrete functional defect, integration requirement or meaningful electrical-risk reduction.

To inspect the selected revision from the repository root:

```bash
git fetch origin
git show --stat a9d475e4ed95be92d41dab82fc9ac886f93c7532
git diff a9d475e4ed95be92d41dab82fc9ac886f93c7532 HEAD -- src/ info.yaml physical/rtl.sha256
git branch -a
git tag --list
```

A diff in hardware-related paths requires review before claiming that the current branch matches the successful implementation. A documentation-only commit does not regenerate or invalidate the already archived GDS artifact, but the fabrication artifact remains associated with its original source commit.

Suggested release references, if not already created, are `release/hardware-v1.0` and `v1.0-hardware`, both pointing to the selected commit. Do not move existing release tags silently.

## 8. Evidence and reproducibility

**Authoritative selected build:** [`a9d475e4ed95be92d41dab82fc9ac886f93c7532`](https://github.com/knight-edes/Aalu-ASIC/commit/a9d475e4ed95be92d41dab82fc9ac886f93c7532)

**Workflow:** [GDS #3](https://github.com/knight-edes/Aalu-ASIC/actions/runs/51538381600)

Preserve the original archives and their checksums together:

| Artifact | Evidence |
| --- | --- |
| `GDS_logs.zip` | Physical implementation logs, resolved settings, final STA, routing and DRC/LVS reports |
| `tt_submission.zip` | Selected GDS, mapped netlist, physical abstract, parasitics, source, metrics and commit metadata |
| `gds_render.zip` | Visualization of final physical layout |
| `precheck_reports.zip` | Official precheck XML and detailed rule reports |
| `gatelevel_test_results.zip` | Functional gate-level results XML and waveform |

Useful report locations in the selected submission include:

- `tt_submission/commit_id.json`
- `tt_submission/resolved.json`
- `tt_submission/stats/metrics.csv`
- `src/config.json`
- `src/tt_um_aalu.v`

For historical logs, inspect `runs/wokwi/final/metrics.json`, the final `*-openroad-stapostpnr/summary.rpt`, and the corner-specific `max.rpt`, `checks.rpt` and `violator_list.rpt` files. Flow step numbering may differ between runs.

## 9. Conclusion

Five physical implementation experiments established the trade-off between congestion, timing closure and electrical repair aggressiveness. The estimated worst-corner Fmax increased from 45.67 MHz in the initial implementation to 60.33 MHz in the selected implementation, while retaining the full programmable dual-engine architecture.

GDS #3 remains the hardware release baseline. GDS #4 and #5 remain experimental branches, with their results documented for future electrical optimization. The next development focus is the software toolchain, protocol demonstrations, system integration and competition documentation.
