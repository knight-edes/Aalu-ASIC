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

wire f_map_enable = io_enable && !rst;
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

// Independent composition checks: synchronizer, modulo-32 input windows,
// priority and contention for arbitrary engine data/direction/base.
reg [1:0] f_history=0;
always @(posedge clk) begin
    f_history <= {f_history[0],1'b1};
    if (f_history[0] && $past(rst)) assert(gpio_sync == 0);
    if (f_history[1] && !$past(rst)) begin
        if ($past(rst,2)) assert(gpio_sync == 0);
        else assert(gpio_sync == $past(f_raw,2));
    end
    if (rst) assert({gpio_out,gpio_oe,contention,pin_out,pin_io_out,pin_io_oe} == 0);
    cover(rst && (|engine_oe));
end
(* anyconst *) reg [4:0] f_pin;
wire [NUM_ENGINES-1:0] f_drive,f_value,f_lower;
genvar e,j;
generate for(e=0;e<NUM_ENGINES;e=e+1) begin : f_eng
    wire [4:0] f_offset=f_pin-win_base[5*e+:5];
    assign f_drive[e]=(f_offset<8)&&engine_oe[8*e+f_offset[2:0]];
    assign f_value[e]=engine_out[8*e+f_offset[2:0]];
    if(e==0) assign f_lower[e]=1'b0;
    else assign f_lower[e]=|f_drive[e-1:0];
    always @(posedge clk) if(!rst) begin
        if(f_drive[e]&&!f_lower[e]) assert(gpio_out[f_pin]==f_value[e]);
        cover(f_drive[e]&&!f_lower[e]&&gpio_oe[f_pin]);
    end
    for(j=0;j<8;j=j+1) begin : f_local
        wire [4:0] f_index=win_base[5*e+:5]+j;
        always @(posedge clk) assert(engine_in[8*e+j]==gpio_sync[f_index]);
    end
end endgenerate
always @(posedge clk) if(!rst) begin
    assert(gpio_oe[f_pin]==(|f_drive));
    assert(contention[f_pin]==(|(f_drive&f_lower)));
    if(!(|f_drive)) assert(!gpio_out[f_pin]);
    cover(win_base[4:0]==31 && f_pin==0 && f_drive[0] && pin_io_oe[0]);
    cover(f_pin==8 && gpio_oe[f_pin]); // request on an input-only logical pin
    cover(f_pin==31 && gpio_oe[f_pin]); // request on an unmapped logical pin
end
generate if(NUM_ENGINES>1) begin : f_conflict
    always @(posedge clk) if(!rst) cover(f_pin==0 && (&f_drive) && contention[0] && pin_io_oe[0]);
end endgenerate

endmodule
`default_nettype wire
