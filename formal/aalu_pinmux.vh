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
