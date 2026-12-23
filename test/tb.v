`timescale 1ns/1ps
`default_nettype none
module tb;
    reg clk, rst_n, ena;
    reg [7:0] ui_in, uio_in;
    wire [7:0] uo_out, uio_out, uio_oe;
    tt_um_aalu dut (
        .clk(clk), .rst_n(rst_n), .ena(ena),
        .ui_in(ui_in), .uo_out(uo_out), .uio_in(uio_in),
        .uio_out(uio_out), .uio_oe(uio_oe)
    );
    // Keep waveforms at the public interface to limit GL artifact size.
    initial begin
        $dumpfile("tb.vcd");
        $dumpvars(1, tb);
    end
endmodule
`default_nettype wire
