# Run from any directory using yosys -c path/to/synth.tcl
set root [file dirname [file dirname [file normalize [info script]]]]
cd $root
file mkdir reports build
foreach f {aalu_engine aalu_fifo aalu_clkdiv aalu_toolkit aalu_edge} {
    yosys read_verilog src/$f.v
}
yosys hierarchy -check -top aalu_engine
yosys proc
yosys opt
yosys check -assert
yosys select -assert-none {t:$dlatch} {t:$adlatch} {t:$dlatchsr}
# Preserve hierarchy for per-module utilization.
yosys synth -top aalu_engine
yosys check -assert
yosys tee -o reports/synthesis_stats.txt stat
yosys flatten
yosys opt_clean
yosys check -assert
yosys tee -o reports/cell_stats.txt stat
yosys write_verilog -noattr build/aalu_engine_netlist.v
yosys write_json build/aalu_engine.json
