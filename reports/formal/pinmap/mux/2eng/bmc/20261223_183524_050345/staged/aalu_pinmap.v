`default_nettype none
// Fixed physical capabilities, independent of the shuttle wrapper.
// io_enable gates outputs only. Input synchronization stays in aalu_pinmux.
module aalu_pinmap (
    input wire io_enable,
    input wire [4:0] pin_in,
    input wire [7:0] pin_io_in,
    output wire [6:0] pin_out,
    output wire [7:0] pin_io_out, pin_io_oe,
    output wire [31:0] gpio_in,
    input wire [31:0] gpio_out, gpio_oe
);
    assign gpio_in[7:0] = pin_io_in;
    assign gpio_in[31:18] = 14'b0;
    genvar p;
    generate for (p=0; p<5; p=p+1) begin : pairs
        assign gpio_in[8+2*p] = pin_in[p];
        assign gpio_in[9+2*p] = 1'b0;
        assign pin_out[p] = io_enable & gpio_oe[9+2*p] & gpio_out[9+2*p];
    end endgenerate
    assign pin_out[5] = io_enable & gpio_oe[18] & gpio_out[18];
    assign pin_out[6] = io_enable & gpio_oe[19] & gpio_out[19];
    assign pin_io_oe = {8{io_enable}} & gpio_oe[7:0];
    assign pin_io_out = pin_io_oe & gpio_out[7:0];
endmodule
`default_nettype wire
