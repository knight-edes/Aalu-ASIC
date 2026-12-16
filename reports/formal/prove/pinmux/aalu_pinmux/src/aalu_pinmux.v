`default_nettype none
module aalu_pinmux (
    input wire clk, rst,
    input wire [19:0] win_base,
    input wire [31:0] engine_out, engine_oe,
    input wire [31:0] gpio_in,
    output wire [31:0] gpio_sync,
    output wire [31:0] engine_in,
    output reg [31:0] gpio_out, gpio_oe, contention
);
    (* ASYNC_REG = "TRUE" *) reg [31:0] sync1, sync2;
    always @(posedge clk) begin
        if (rst) begin sync1 <= 0; sync2 <= 0; end
        else begin sync1 <= gpio_in; sync2 <= sync1; end
    end
    assign gpio_sync = sync2;
    wire [31:0] mapped_out [0:3];
    wire [31:0] mapped_oe [0:3];
    genvar e;
    generate for (e=0; e<4; e=e+1) begin : windows
        wire [4:0] base = win_base[5*e +: 5];
        wire [5:0] reverse = 6'd32 - {1'b0,base};
        wire [31:0] data = {24'b0,engine_out[8*e +: 8]};
        wire [31:0] oe = {24'b0,engine_oe[8*e +: 8]};
        wire [31:0] rotated_in = (sync2 >> base) | (sync2 << reverse);
        assign engine_in[8*e +: 8] = rotated_in[7:0];
        assign mapped_out[e] = (data << base) | (data >> reverse);
        assign mapped_oe[e] = (oe << base) | (oe >> reverse);
    end endgenerate
    integer i;
    always @* begin
        gpio_out = 0; gpio_oe = 0; contention = 0;
        if (!rst) begin
            for (i=3; i>=0; i=i-1) begin
                contention = contention | (gpio_oe & mapped_oe[i]);
                gpio_out = (gpio_out & ~mapped_oe[i]) | (mapped_out[i] & mapped_oe[i]);
                gpio_oe = gpio_oe | mapped_oe[i];
            end
        end
    end

`ifdef FORMAL
reg [1:0] f_history = 0;
always @(posedge clk) begin
    f_history <= {f_history[0],1'b1};
    if (f_history[0] && $past(rst)) assert(gpio_sync == 0);
    if (f_history[1] && !$past(rst)) begin
        if ($past(rst,2)) assert(gpio_sync == 0);
        else assert(gpio_sync == $past(gpio_in,2));
    end
    if (rst) assert({gpio_out,gpio_oe,contention} == 0);
end
// Direct indexing, independent of DUT rotation network.
(* anyconst *) reg [4:0] f_pin;
wire [3:0] f_drive, f_value;
genvar f_e, f_l;
generate for (f_e=0; f_e<4; f_e=f_e+1) begin : f_engine
    wire [4:0] f_offset = f_pin - win_base[5*f_e +: 5];
    assign f_drive[f_e] = (f_offset < 8) && engine_oe[8*f_e + f_offset[2:0]];
    assign f_value[f_e] = engine_out[8*f_e + f_offset[2:0]];
    for (f_l=0; f_l<8; f_l=f_l+1) begin : f_local
        wire [4:0] f_index = win_base[5*f_e +: 5] + f_l;
        always @(posedge clk) assert(engine_in[8*f_e+f_l] == gpio_sync[f_index]);
    end
end endgenerate
wire f_multi = (f_drive[0] && |f_drive[3:1]) || (f_drive[1] && |f_drive[3:2]) || (f_drive[2] && f_drive[3]);
always @(posedge clk) if (!rst) begin
    assert(gpio_oe[f_pin] == (|f_drive));
    assert(contention[f_pin] == f_multi);
    if (f_drive[0]) assert(gpio_out[f_pin] == f_value[0]);
    else if (f_drive[1]) assert(gpio_out[f_pin] == f_value[1]);
    else if (f_drive[2]) assert(gpio_out[f_pin] == f_value[2]);
    else if (f_drive[3]) assert(gpio_out[f_pin] == f_value[3]);
    else assert(!gpio_out[f_pin]);
    cover(f_drive == 4'b1111 && contention[f_pin]);
    cover(f_drive == 4'b1000 && gpio_oe[f_pin]);
    cover(win_base[4:0] == 31 && f_pin == 0 && f_drive[0]);
end

`endif
endmodule
`default_nettype wire
