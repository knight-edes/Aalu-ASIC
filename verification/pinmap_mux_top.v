`default_nettype none
module pinmap_mux_top #(parameter integer NUM_ENGINES=2)(
    input wire clk,rst,io_enable,
    input wire [5*NUM_ENGINES-1:0] win_base,
    input wire [8*NUM_ENGINES-1:0] engine_out,engine_oe,
    input wire [4:0] pin_in,
    input wire [7:0] pin_io_in,
    output wire [6:0] pin_out,
    output wire [7:0] pin_io_out,pin_io_oe,
    output wire [31:0] gpio_in,gpio_sync,gpio_out,gpio_oe,contention,
    output wire [8*NUM_ENGINES-1:0] engine_in
);
    aalu_pinmap u_map(.io_enable(io_enable && !rst),.pin_in(pin_in),
        .pin_io_in(pin_io_in),.pin_out(pin_out),.pin_io_out(pin_io_out),
        .pin_io_oe(pin_io_oe),.gpio_in(gpio_in),.gpio_out(gpio_out),.gpio_oe(gpio_oe));
    aalu_pinmux #(.NUM_ENGINES(NUM_ENGINES)) u_mux(.clk(clk),.rst(rst),
        .win_base(win_base),.engine_out(engine_out),.engine_oe(engine_oe),
        .gpio_in(gpio_in),.gpio_sync(gpio_sync),.engine_in(engine_in),
        .gpio_out(gpio_out),.gpio_oe(gpio_oe),.contention(contention));
endmodule
`default_nettype wire
