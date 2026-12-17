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
wire [NUM_ENGINES-1:0] f_drive, f_value;
genvar f_e, f_l;
generate for (f_e=0; f_e<NUM_ENGINES; f_e=f_e+1) begin : f_engine
    wire [4:0] f_offset = f_pin - win_base[5*f_e +: 5];
    assign f_drive[f_e] = (f_offset < 8) && engine_oe[8*f_e + f_offset[2:0]];
    assign f_value[f_e] = engine_out[8*f_e + f_offset[2:0]];
    for (f_l=0; f_l<8; f_l=f_l+1) begin : f_local
        wire [4:0] f_index = win_base[5*f_e +: 5] + f_l;
        always @(posedge clk) assert(engine_in[8*f_e+f_l] == gpio_sync[f_index]);
    end
end endgenerate
// Independent pairwise contention and priority checks.
wire [NUM_ENGINES-1:0] f_has_lower;
genvar f_k;
generate for (f_k=0; f_k<NUM_ENGINES; f_k=f_k+1) begin : priority_check
    if (f_k == 0) assign f_has_lower[f_k] = 1'b0;
    else assign f_has_lower[f_k] = |f_drive[f_k-1:0];
    always @(posedge clk) if (!rst) begin
        if (f_drive[f_k] && !f_has_lower[f_k])
            assert(gpio_out[f_pin] == f_value[f_k]);
        cover(f_drive[f_k] && !f_has_lower[f_k] && gpio_oe[f_pin]);
    end
end endgenerate
always @(posedge clk) if (!rst) begin
    assert(gpio_oe[f_pin] == (|f_drive));
    assert(contention[f_pin] == (|(f_drive & f_has_lower)));
    if (!(|f_drive)) assert(!gpio_out[f_pin]);
    cover(win_base[4:0] == 31 && f_pin == 0 && f_drive[0]);
end
generate if (NUM_ENGINES > 1) begin : conflict_cover
    always @(posedge clk) if (!rst)
        cover((&f_drive) && contention[f_pin]);
end endgenerate
