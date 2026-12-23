`default_nettype none
module pinmap_adapter_formal(
    input wire clk,io_enable,
    input wire [4:0] pin_in,
    input wire [7:0] pin_io_in,
    input wire [31:0] gpio_out,gpio_oe
);
    wire [6:0] pin_out;
    wire [7:0] pin_io_out,pin_io_oe;
    wire [31:0] gpio_in;
    aalu_pinmap dut(.io_enable(io_enable),.pin_in(pin_in),.pin_io_in(pin_io_in),
        .pin_out(pin_out),.pin_io_out(pin_io_out),.pin_io_oe(pin_io_oe),
        .gpio_in(gpio_in),.gpio_out(gpio_out),.gpio_oe(gpio_oe));
endmodule
`default_nettype wire
