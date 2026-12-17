# AALU core integration v0.1

Baseline: aalu_pre_integration_review_v2.zip. No existing RTL or runner is replaced.

The core exposes the register-file host bus and 32-bit logical GPIO input, output and output-enable. NUM_ENGINES defaults to 2; supported values 1–4. Engine ID equals generate index, with relative IRQ modulo four unchanged. Engine 0 occupies the least significant slice of every packed bus. All instances share clk and rst. Engine data width and FIFO depth retain their defaults (16 and 4).

IMEM fetch is asynchronous, GPIO global and local inputs both originate at the existing PINMUX synchronizer. IRQ set/clear are combined by the existing IRQ module. Contention is visible through register reads. No extra registers, arbitration, clock domains, SPI or USB logic are introduced.

Host must capture read data and error before the accepting rising edge, particularly RXFIFO. Disable engines, initialize reachable IMEM, configure, restart engines and divider, then enable. Disable does not release GPIO. Do not change pin windows while outputs are enabled except deliberately in tests. Forced instructions have no completion handshake. IMEM is not reset. All existing register map rules apply.

Run from repository root:

```
iverilog -g2012 -Wall -tnull -s aalu_core src/aalu_*.v
python verification/run_integrated_core.py --engines 2
```

The two tests exercise concurrent FIFO round trips, relative IRQ, GPIO windows, contention, reset, global WAIT GPIO and cross-engine WAIT IRQ. They use only external core ports. They are initial smoke/integration tests, not exhaustive integrated verification. Formal integration properties, randomized concurrency, cycle-level model and physical timing are deferred. No HDL tools were available in the packaging environment; tests have not been executed.
