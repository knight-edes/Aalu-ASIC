# Final core verification v0.2

Additive package against review v4. No production RTL changes. Run from repository root.

- `python verification/run_core_final.py --engines 2 --cycles 1000`
- `python formal/run_integrated_final.py --engines 2 --mode bmc --depth 12 --timeout 600`
- Run simulation for N=1..4, seeds 42 and 123, 10000 cycles each.
- Run formal cover (depth 24) and prove for N=1..4. The new property file includes the original properties and adds per-pin priority, contention, RX pop and IRQ race reachability, and selected config isolation.

Simulation includes independent fractional timing checks over 256 intervals, CRC known answers, NRZI mode 1 TX/RX, equal-run stuffing TX/RX/error, rising-edge period, exhaustive address access while disabled, GPIO release priority, IRQ races, forced overwrite and reset, and a cycle reference using existing Engine models with independent host FIFO acceptance, IRQ aggregation and input synchronization. The toolkit engines retain independent state but forced instructions are issued sequentially by the host. Lockstep is restricted to an echo/IRQ workload and selected host transactions, not a complete arbitrary-program core model. Edge absolute timestamp and other toolkit modes remain covered by prior modular tests, not newly exhaustively tested here. Formal isolation checks three selected configuration fields. No claim of complete ISA or physical verification.

Reports are isolated under reports/simulation/core_final and reports/formal/integrated_final. Keep previous reports. Python syntax and CLI parsing checked locally; HDL tools and Cocotb unavailable, so simulation and formal compilation/results are unverified. Treat timeouts as inconclusive. If any failure occurs, preserve logs and investigate before modifying RTL.
