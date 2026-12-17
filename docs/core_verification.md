# Integrated verification extension

Additive package, no RTL or existing runners replaced. Baseline: pre-integration review v3.

Stress: independent seeded host traffic and per-engine ordered echo scoreboards, fractional dividers, full/empty rejection using observed pre-edge FIFO levels, invalid requests, bounded drain. Directed: disabled forced SET, toolkit enable/reset, FIFO restart retention and flush, wrapped GPIO windows, reset. This is not a cycle-accurate integrated model or a complete toolkit data-path test.

Formal: full real hierarchy, only core properties injected. Initial reset assumed; later reset and all host inputs unrestricted. No assumption that software loads valid instructions. Checks routing, bounds, IRQ recurrence, reset/flush, invalid transaction side effects. Covers command acceptance, FIFO full/empty and nonempty flush. PDR may be expensive; timeout is inconclusive. Existing local SBY AIG undef patch may be required. No claim of full ISA proof or GPIO arbitration proof at this layer.

Run from root: python verification/run_core_stress.py --engines 2 --seed 42 --cycles 100000; python formal/run_integrated.py --engines 2 --mode cover --depth 24; python formal/run_integrated.py --engines 2 --mode prove. Reports are timestamped and include source hashes. Repeat for all counts and seeds. HDL tools not available in package creation environment; execute locally before acceptance.
