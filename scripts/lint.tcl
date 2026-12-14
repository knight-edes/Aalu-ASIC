# Run from any directory using yosys -c path/to/lint.tcl
set root [file dirname [file dirname [file normalize [info script]]]]
cd $root
file mkdir reports

foreach f {aalu_engine aalu_fifo aalu_clkdiv aalu_toolkit aalu_edge} {
    yosys read_verilog src/$f.v
}
yosys hierarchy -check -top aalu_engine
yosys proc
yosys opt
yosys tee -o reports/rtl_stats.txt stat
yosys check -assert
# Fail on surviving inferred latches.
yosys select -assert-none {t:$dlatch} {t:$adlatch} {t:$dlatchsr}
