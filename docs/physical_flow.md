# Aalu physical design baseline (Phase 4H.8)

Target: March 2027 / ttihp27a, ihp-sg13cmos5l, 8x4 tiles, 60 MHz,
16.6666666667 ns clock period, 60% initial placement density. No RTL edits.

## Install

Extract from repository root. Check for collisions before overwriting existing
workflows or config. Keep the existing info.yaml, or copy physical/info.reference.yaml
if missing. Confirm the existing open-source LICENSE (not provided by this package).

    python -m pip install 'PyYAML>=6,<7'
    python physical/check_setup.py
    git status --short
    git diff -- src/*.v

Hashes normalize CRLF to LF; no RTL files are distributed. The manifest is taken
from aalu_post_tt_wrapper.zip. Do not regenerate it to bypass a mismatch. Compare
with the verified baseline and investigate any intentional changes first.

Commit the explicit integration files, push, check the test workflow, then run
gds manually from Actions. The manual trigger avoids costly repeated hardening.
The optional viewer requires GitHub Pages configured to use Actions. Precheck and
GL tests are automatic on successful GDS build. Check all job statuses.

## Testing

On Linux/WSL with make, Icarus and Python installed:

    python -m pip install -r test/requirements.txt
    cd test
    make clean
    make
    python -m cocotb_tools.check_results results.xml

RTL runs the three archived wrapper tests at seed 42. GL uses one new functional
smoke test via the same Board driver on the mapped netlist. It covers IDs, errors,
dual FIFO echo, pin reads, mixed outputs and long deselection/reset recovery.
No SDF is applied. The original three-seed RTL and formal evidence remains in
reports/; this is not a replacement for those suites.

## First run evidence

Download GDS_logs, tt_submission, gds_render, gatelevel_test_results, and any
precheck artifact; on failure look for aalu-partial-physical-run and the failing
job log. Record the Git commit, action ref and resolved tool/PDK revision from
logs and pdk.json. Do not commit generated netlists, PDKs or runs accidentally.
Inspect mapped cell area, available core area, utilization, WNS/TNS at all corners,
unconstrained paths, critical path endpoints, routing/antenna/DRC/LVS, and precheck.
A green GDS job alone is not timing sign-off. The default template disables its
internal KLayout DRC stage; the separate official precheck remains mandatory.

## Constraints policy

Default template configuration with only CLOCK_PERIOD changed from 20 ns.
No custom SDC or false paths for the first diagnostic run. After reports are
available, review async SPI/GPIO input first-stage paths, synchronizer second
stages, reset recovery/removal, MISO launch timing and pad/mux budget; avoid
blanket exceptions. Do not lower clock or raise density just to silence failures.

## Local fallback

Use WSL2 Ubuntu/Linux + Docker and the official guide if CI times out. Match
LibreLane and PDK versions to the actual ttihp27a action logs, not old tutorials.
At preparation time the action defaults to LibreLane 3.1.0rc1 for CMOS5L.

Upstream references (checked 2026-12-23):
- https://github.com/TinyTapeout/ttihp-verilog-template
- https://github.com/TinyTapeout/tt-gds-action/blob/ttihp27a/action.yml
- https://github.com/TinyTapeout/tt-gds-action/blob/ttihp27a/gl_test/action.yml
- https://www.tinytapeout.com/guides/local-hardening/
- https://blog.janestreet.com/protocol-emulator-asic-competition/

Static package validation only: no Icarus, LibreLane, PDK or Docker in generation
environment. First RTL/GDS/GL/precheck execution is pending.
