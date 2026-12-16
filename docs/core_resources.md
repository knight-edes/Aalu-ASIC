# Core v0.1:

Packed buses use engine 0 in the least significant slice. IMEM is 64 x 16, four asynchronous read ports, one synchronous write port. No reset or initialization of memory. Host must load reachable instructions, then restart engines (including prefetch) before enabling them. Writes while executing are not supported by the proposed host contract; the memory itself does not enforce this. Same-address reads show old contents before the write edge and new contents after settling. No host readback port yet.

IRQ flags reset synchronously to zero. All four engine requests and host requests are OR-reduced separately; set wins over clear. Requests are sampled at the rising edge. No asynchronous clock crossings here.

Run `python verification/run_core.py --module all`. Existing verification runner is unchanged. No new dependencies. No formal proof or technology mapping is included in this increment.
