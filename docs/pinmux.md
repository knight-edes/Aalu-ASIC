# GPIO pinmux contract
Engine e uses win_base[5*e+:5] and engine_{in,out,oe}[8*e+:8]. Engine 0 has highest priority. Local bit j maps to (base+j)%32. gpio_sync feeds every engine's global gpio_in port; engine_in feeds win_in. Input samples pass through two synchronous-reset registers. Outputs and contention are combinational; rst immediately masks them to zero. Undriven gpio_out is zero. Contention is live, not sticky. No engine enable gate: a stopped engine retains its pin directions; core must initialize directions before releasing reset. Configure bases while outputs are disabled to avoid unintended drive; no glitch-free remapping guarantee. Open drain requires external pull-up and software keeping output data zero. No internal tristates. Physical pads are wrapper responsibility. Synchronizer attributes are hints; physical CDC implementation must be checked.

Run from repository root:
```
iverilog -g2012 -Wall -tnull -s aalu_pinmux src/aalu_pinmux.v
yosys -p "read_verilog src/aalu_pinmux.v; hierarchy -check -top aalu_pinmux; synth -top aalu_pinmux; check; stat"
python verification/run_pinmux.py
```
No formal proof or physical mapping included. Compare rotation implementation with alternatives if mapped area is excessive.
