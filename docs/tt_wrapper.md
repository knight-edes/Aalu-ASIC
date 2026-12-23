# Aalu production wrapper, v1 candidate

`tt_um_aalu` instantiates exactly two engines through `aalu_core`, plus
`aalu_spi` and `aalu_pinmap`. Existing modules, ISA, registers, SPI commands and
logical pin map are unchanged. The wrapper is the only new production RTL.

## Pins

- ui_in[2:0] individually: bit 0 CS_N, bit 1 SCLK, bit 2 MOSI (active-low CS, mode 0).
- ui_in[7:3]: IN0..IN4, logical 8,10,12,14,16 respectively (bit 3 IN0).
- uo_out[0]: MISO, forced low if not selected or reset; point-to-point only.
- uo_out[7:1]: OUT0..OUT6, logical 9,11,13,15,17,18,19 respectively.
- uio[7:0]: bidirectional logical 0..7. OE high drives, OE low releases.
- clk: target 60 MHz, rst_n active low, ena active high.

Dedicated outputs drive low when logical OE is low. Reads of output-only and
unmapped pins yield zero. GPIO registers report logical requests, not pad state.

## Reset and enable contract

Assert rst_n low at startup. Either rst_n low or ena low asynchronously sets a
two-stage reset-release register, masks all physical outputs (uio_oe zero), and
asserts internal reset. Core/SPI state reset synchronously on clock edges; hold
reset for at least two system clocks in normal operation. After both signals are
high the internal reset remains asserted through two rising edges. No gated
clock. A pulse between clocks is caught in RTL, but electrical minimum pulse
width, recovery/removal and metastability remain physical sign-off tasks. Do not
rely on pulse capture below characterized timing. A power-down loses state.

Host startup: provide stable clock, keep SPI CS high and SCLK low; select and
reset the project; wait at least 300 ns after release at 60 MHz (includes SPI
startup/rearm). Read CHIP_ID=AA10, VERSION=0100, CAPABILITIES=2B22. Keep engines
disabled, load all reachable IMEM words (no reset of memory), write configuration,
restart selected engines, then enable. After reset/deselection repeat initialization.
Do not retry interrupted transactions blindly; accepted pre-reset side effects
are not rolled back, and reset clears ordinary state but not IMEM storage in RTL.
Host SPI retains its 40-bit format and 5 MHz target with >=100 ns SCLK high/low,
>=200 ns CS setup/hold/inactive. After reset require real CS high interval.

## Verification commands (repository root)

```
iverilog -g2012 -Wall -tnull -s tt_um_aalu src/aalu_*.v src/tt_um_aalu.v
python verification/run_tt_wrapper.py --seed 42
python formal/run_tt_wrapper.py --mode bmc --depth 20 --timeout 600
for seed in 123 2026; do python verification/run_tt_wrapper.py --seed "$seed" || exit 1; done
python formal/run_tt_wrapper.py --mode cover --depth 20 --timeout 600
python formal/run_tt_wrapper.py --mode prove --timeout 900
python verification/run_tt_wrapper.py --synth
```

Simulation: 3 tests per seed, public pins only. SPI ID/errors, FIFO echo both
engines, extra clocks and asymmetric timing, physical pin mapping, drive/release,
contention, mixed-direction firmware, reset/deselection and short reset pulses,
CS held low across reset. Formal: actual wrapper with all production modules,
initial sampled reset assumption, output mapping, host suppression, two-cycle
release and no stale logical drive at release; three reset/reselection covers.
Uses async2sync sampled-clock abstraction, not physical pulse or CDC proof.
Full-core PDR may be expensive; timeout is inconclusive, not PASS. Reports are
separate timestamped directories with SHA-256 input hashes. No prior regressions
need repeating unless production modules change.

## Physical flow (next milestone)

Root info.yaml is draft metadata following official IHP template yaml_version 6.
Confirm authorship/top-module uniqueness, merge official main-branch CMOS5L
workflow and configuration, use the actual template test harness and check pin
metadata. 8x4 allocation and 60 MHz are targets. No GDS, precheck, gate-level
simulation, STA or physical sign-off is produced by this package. Do not claim
60 MHz closure without STA; reset/CDC paths need explicit review.

References: https://blog.janestreet.com/protocol-emulator-asic-competition/ and
https://github.com/TinyTapeout/ttihp-verilog-template .
