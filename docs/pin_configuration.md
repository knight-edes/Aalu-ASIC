# AALU fixed physical pin capabilities (pre-wrapper, v1 proposal)

## Scope and mapping

New `src/aalu_pinmap.v` is a stateless adapter between the unchanged 32-bit
logical GPIO interface and 5 dedicated inputs, 7 dedicated outputs and 8
bidirectional signals. Host SPI, clock, reset and enable are not part of this
module. Pin names are abstract; the actual TT pad mapping is a later step.

| Logical GPIO | Abstract physical pin | Capability |
|---|---|---|
| 0–7 | pin_io[0–7] | Bidirectional |
| 8 | pin_in[0] | Input only |
| 9 | pin_out[0] | Output only |
| 10 | pin_in[1] | Input only |
| 11 | pin_out[1] | Output only |
| 12 | pin_in[2] | Input only |
| 13 | pin_out[2] | Output only |
| 14 | pin_in[3] | Input only |
| 15 | pin_out[3] | Output only |
| 16 | pin_in[4] | Input only |
| 17 | pin_out[4] | Output only |
| 18 | pin_out[5] | Output only |
| 19 | pin_out[6] | Output only |
| 20–31 | None | Unmapped |

Read-capable mask = 0x000155FF; drive-capable mask = 0x000EAAFF;
bidirectional mask = 0x000000FF. Output-only and unmapped input bits are zero.
No output latch loopback. Bidirectional input always samples `pin_io_in`,
including when driven; the external pad/testbench supplies that value.

All eight bidirectional pins remain contiguous. Interleaving dedicated pins
allows mixed-direction protocols in a single 8-pin window: e.g. UART IN0/OUT0
at 8/9, SPI master IN0/OUT0/OUT1/OUT2 at 8/9/11/13, SPI slave IN0/IN1/IN2/OUT0
at 8/10/12/9. These are candidate allocations, not verified protocol implementations.

## Behavior and compatibility

- Logical `WIN_BASE` and modulo-32 windows are unchanged. `SET PINDIRS`,
  `OUT PINDIRS`, side-set direction control, and pinmux arbitration are unchanged.
- Dedicated outputs are **always physical outputs**, not tristatable: they drive
  zero if logical OE is clear or `io_enable=0`, otherwise the requested data.
- Bidirectional OE = logical OE AND `io_enable`; data = logical data AND
  physical OE. Direction is dynamic per engine, not configured by a new register.
  Open drain: preload zero, assert OE to drive low, release OE for high via an
  external pull-up. The adapter does not implement electrical pull-ups.
- Input-only and unmapped logical drive requests have no physical effect. They
  are not errors: GPIO_OUT/OE and CONTENTION registers still report logical
  requests/arbitration, not physical capabilities. GPIO_IN remains the existing
  synchronized input sample. CAPABILITIES still describes 32 logical pins;
  the SDK/assembler should use this documented board mapping separately.
- Input mapping is unconditional, even when io_enable=0. The existing pinmux
  is the only input synchronizer. io_enable gates outputs combinationally;
  it neither resets the core nor clears stored directions. Re-enabling without
  reset can immediately restore old outputs. Test harnesses gate it with !rst.
  The final wrapper must define reset/ena behavior and safe deassertion.
- Existing engines and register map are untouched; no crossbar or new state.
  Releasing OE before remapping is still required. No glitch-free live remap
  or async physical timing guarantees. All 32 logical pins continue to exist.

## Files and verification

`verification/pinmap_mux_top.v` composes the adapter with the existing pinmux;
`verification/pinmap_core_top.v` composes with the real core over the original
host bus. Both are verification-only, not the production TT wrapper.

From repository root (Git Bash, existing Cocotb/OSS CAD environment):

```sh
python verification/pinmap_selftest.py
iverilog -g2012 -Wall -tnull -s aalu_pinmap src/aalu_pinmap.v
python verification/run_pinmap.py --target adapter --seed 42
python verification/run_pinmap.py --target mux --engines 2 --seed 42
python verification/run_pinmap.py --target core --engines 2 --seed 42
python formal/run_pinmap.py --target adapter --mode bmc --depth 12
python formal/run_pinmap.py --target mux --engines 2 --mode bmc --depth 12
```

Stop at a failure and inspect the log. For closure (includes the preliminary
seed-42 N=2 simulation, which need not be repeated):

```sh
set -o pipefail
for seed in 42 123 2026; do
  python verification/run_pinmap.py --target adapter --seed "$seed" || exit 1
done
for n in 1 2 3 4; do
  for seed in 42 123 2026; do
    python verification/run_pinmap.py --target mux --engines "$n" --seed "$seed" || exit 1
    python verification/run_pinmap.py --target core --engines "$n" --seed "$seed" || exit 1
  done
done
for mode in prove cover; do
  python formal/run_pinmap.py --target adapter --mode "$mode" --depth 12 || exit 1
  for n in 1 2 3 4; do
    python formal/run_pinmap.py --target mux --engines "$n" --mode "$mode" --depth 12 || exit 1
  done
done
python verification/run_pinmap_synth.py --target adapter
for n in 1 2 3 4; do
  python verification/run_pinmap_synth.py --target mux --engines "$n" || exit 1
  python verification/run_pinmap_synth.py --target core --engines "$n" || exit 1
done
```

Adapter test: all 8192 input vectors, 256 single-bit data/OE/gate cases,
5000 random combinations, four gate transitions per seed. Mux test: all
256 engine window/local-pin pairs per engine, 32*2^N driver subsets,
5000 random cases with reset and output gating, exact two-stage input delay,
priority, contention and physical outputs. Core: 3 Cocotb tests per run;
physical input register reads, all 32 windows per engine via MOV/PUSH,
all 32 logical drive/release paths per engine via SET, overlapping engines,
logical readback, gate/reset, an enabled WAIT-based mixed-direction program,
OUT PINDIRS and direction side-set. Core test has ideal independent inputs,
not electrical bus resolution or analog behavior. No SPI retest until wrapper.

Formal: adapter harness has arbitrary logical data/OE, raw input and gate;
no restrictions. Composition has arbitrary engine data/OE/bases and inputs,
proof of mapping, sync recurrence after reset/history, local windows, priority,
contention and output safety. `anyconst` selects a symbolic logical pin;
prove quantifies all pins. Five adapter covers; composition has 9+N covers
plus one conflict cover for N>1 (10,12,13,14 for N=1,2,3,4 respectively).
BMC checks bounded safety; PDR proves assertions; COVER checks reachability.
No assumptions on initial sync state until enough history is available.
Formal checks use digital sampled clocks, not analog propagation or CDC MTBF.

Reports under `reports/{simulation,formal,synthesis}/pinmap/...`, timestamped,
source and test/property hashes. Expected 27 simulation runs / 51 Cocotb tests
for full matrix, 2 preliminary BMC + 10 prove/cover runs, 9 synthesis runs.
Check all XML cases pass without skips, all formal status PASS and all covers
reached, synthesis CHECK 0 problems. Generic cell counts are not mapped area.
Existing core/SPI results remain applicable if original RTL is unchanged.
Do not retire original formal runners or modify historical reports here.

## Local validation limits

The package was assembled against aalu_post_spi_integration_v2.zip.
Python syntax, reference model and archive checks are possible locally;
actual Icarus/Cocotb/Yosys/SBY execution requires the user's toolchain.
The adapter is not wired into production until the TT wrapper phase.
