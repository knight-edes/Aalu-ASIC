# SPI final verification
Additive suite; no production RTL changes. Run from repository root.

- `python verification/run_spi_final.py --seed 42`
- Repeat with seeds 123 and 2026.
- `python verification/run_spi_final.py --integrated --engines 2` (repeat 1,3,4).
- `python formal/run_spi_final.py --mode bmc --depth 100 --timeout 600`
- `python formal/run_spi_final.py --mode cover --depth 120 --timeout 600`
- `python formal/run_spi_final.py --mode prove --timeout 900`

Reports are separate under reports/simulation/spi_final and reports/formal/spi_final.
Six original covers remain. Added assertions check local serial shift and output recurrence, not independent end-to-end formal equivalence. Reset boundaries use full SCLK high duration before reset; no sub-cycle reset race claim. CS timing uses 200 ns or longer; phase sweep is 1 ns resolution, not exhaustive analog timing. Asymmetric periods remain within specified minimum high/low times. Host-ready/error changes occur before and after acceptance, not at the exact sampling edge. No metastability or physical timing guarantee.
