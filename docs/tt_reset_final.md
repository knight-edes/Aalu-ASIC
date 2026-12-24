# Reset timing closure tests (GDS #3)

Additive verification only. No RTL or existing tests are replaced. Requires the original wrapper test helpers (`verification/test_tt_wrapper.py`, `isa.py`, `pinmap_model.py`), Icarus and Cocotb. Assumes the two-rising-edge reset release contract and top-level internal wires `rst` and `io_enable`. If a deliberate new architecture changes these names or the release latency, review the contract before adapting the test.

Run from repository root:

```sh
python verification/run_tt_reset_final.py --case stopped_clock_reset
python verification/run_tt_reset_final.py --case reset_phase_sweep
python verification/run_tt_reset_final.py --case overlapping_controls
```

Or run all three once with `python verification/run_tt_reset_final.py`. The runner records XML, configuration, source hashes and a summary in `reports/simulation/tt_reset_final/<timestamp>/`. The cases are deterministic; no additional random seeds are needed.

- Stopped-clock: 2 controls × 2 stopped levels × 2 pulse widths (1, 200 ns) = 8 cases. Release before restarting clock; require reset retained and two rising edges before I/O enable.
- Phase sweep: 2 controls × 17 offsets (0.1 to 16.1 ns after rising edge) × 5 pulse widths (1, 2, 5, 10, 20 ns) = 170 cases. System period 16.666 ns. No deliberate assertion/release exactly on an edge.
- Overlap: 2 assertion orders × 2 release orders × running/stopped clock = 8 cases. Partial release must not rearm reset.

Each case dirties GPIO directions and outputs on both engines, sets nondefault configuration, primes TX and RX FIFOs and IRQ flags, and enables both engines. Checks immediate output masking (after 100 ps simulation settling), reset retention, two-edge release, absence of stale outputs, engine enable/IRQ/FIFO/configuration reset and new SPI transfers. All stimuli use public ports; internal `rst`/`io_enable` probes check the latency that public outputs alone cannot observe. IMEM is initialized once per test and not tested for power-loss retention. The tests sample outputs at specified points, not continuously for sub-cycle glitches. Existing wrapper regressions cover interrupted SPI frames.

This is digital verification, not recovery/removal, metastability, minimum physical pulse-width or power-gating sign-off. The new suite has been syntax-checked against the archived test helpers but not run in an HDL simulator in the package creation environment. The optimized wrapper itself was not supplied for review.
