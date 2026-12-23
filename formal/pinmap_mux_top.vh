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
