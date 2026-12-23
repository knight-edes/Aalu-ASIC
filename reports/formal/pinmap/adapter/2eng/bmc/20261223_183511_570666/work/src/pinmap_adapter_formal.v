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

wire f_map_enable = io_enable;
// Injected into adapter or composition harness; f_map_enable is defined by runner.
// Explicit independent concatenations, no copied generate indices.
wire [31:0] f_raw = {14'b0,1'b0,pin_in[4],1'b0,pin_in[3],1'b0,pin_in[2],1'b0,pin_in[1],1'b0,pin_in[0],pin_io_in};
wire [31:0] f_driven = gpio_out & gpio_oe;
wire [6:0] f_out = {f_driven[19],f_driven[18],f_driven[17],f_driven[15],f_driven[13],f_driven[11],f_driven[9]};
always @(posedge clk) begin
    assert(gpio_in == f_raw);
    assert(pin_out == (f_map_enable ? f_out : 7'b0));
    assert(pin_io_oe == (f_map_enable ? gpio_oe[7:0] : 8'b0));
    assert(pin_io_out == (f_map_enable ? f_driven[7:0] : 8'b0));
    assert((pin_io_out & ~pin_io_oe) == 0);
    cover(f_map_enable && pin_out[0]);
    cover(f_map_enable && pin_io_oe == 8'hff && pin_io_out == 8'hff);
    cover(f_map_enable && pin_io_oe == 8'hff && pin_io_out == 0);
    cover(!f_map_enable && gpio_oe[0] && gpio_out[0]);
    cover(pin_in == 5'h1f && pin_io_in == 8'hff && gpio_in == 32'h000155ff);
end

endmodule
`default_nettype wire
