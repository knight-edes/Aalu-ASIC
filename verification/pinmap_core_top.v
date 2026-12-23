`default_nettype none
// Test integration only. Not the tapeout wrapper.
module pinmap_core_top #(parameter integer NUM_ENGINES=2)(
    input wire clk,rst,io_enable,
    input wire host_wr_en,host_rd_en,
    input wire [7:0] host_addr,
    input wire [15:0] host_wdata,
    output wire [15:0] host_rdata,
    output wire host_ready,host_error,
    input wire [4:0] pin_in,
    input wire [7:0] pin_io_in,
    output wire [6:0] pin_out,
    output wire [7:0] pin_io_out,pin_io_oe
);
    wire [31:0] gpio_in,gpio_out,gpio_oe;
    aalu_pinmap u_map(.io_enable(io_enable && !rst),.pin_in(pin_in),
        .pin_io_in(pin_io_in),.pin_out(pin_out),.pin_io_out(pin_io_out),
        .pin_io_oe(pin_io_oe),.gpio_in(gpio_in),.gpio_out(gpio_out),.gpio_oe(gpio_oe));
    aalu_core #(.NUM_ENGINES(NUM_ENGINES)) u_core(
        .clk(clk),.rst(rst),.host_wr_en(host_wr_en),.host_rd_en(host_rd_en),
        .host_addr(host_addr),.host_wdata(host_wdata),.host_rdata(host_rdata),
        .host_ready(host_ready),.host_error(host_error),.gpio_in(gpio_in),
        .gpio_out(gpio_out),.gpio_oe(gpio_oe));
endmodule
`default_nettype wire
