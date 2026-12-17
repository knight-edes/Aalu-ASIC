`default_nettype none
module aalu_irq #(parameter NUM_ENGINES = 2) (
    input wire clk, rst,
    input wire [8*NUM_ENGINES-1:0] engine_set, engine_clr,
    input wire [7:0] host_set, host_clr,
    output reg [7:0] flags
);
    reg [7:0] s, c;
    integer i;
    always @* begin
        s = host_set;
        c = host_clr;
        for (i=0; i<NUM_ENGINES; i=i+1) begin
            s = s | engine_set[8*i +: 8];
            c = c | engine_clr[8*i +: 8];
        end
    end
    always @(posedge clk)
        if (rst) flags <= 8'b0;
        else flags <= (flags & ~c) | s;

`ifdef FORMAL
reg f_valid = 0;
always @(posedge clk) f_valid <= 1;
genvar f_b;
generate for (f_b=0; f_b<8; f_b=f_b+1) begin : f_flag
    wire [NUM_ENGINES-1:0] f_sets, f_clrs;
    genvar f_e;
    for (f_e=0; f_e<NUM_ENGINES; f_e=f_e+1) begin : sources
        assign f_sets[f_e] = engine_set[8*f_e+f_b];
        assign f_clrs[f_e] = engine_clr[8*f_e+f_b];
    end
    wire f_set = host_set[f_b] || (|f_sets);
    wire f_clr = host_clr[f_b] || (|f_clrs);
    always @(posedge clk) if (f_valid) begin
        if ($past(rst)) assert(!flags[f_b]);
        else if ($past(f_set)) assert(flags[f_b]);
        else if ($past(f_clr)) assert(!flags[f_b]);
        else assert(flags[f_b] == $past(flags[f_b]));
        cover($past(!rst && f_set && f_clr) && flags[f_b]);
        cover($past(!rst && flags[f_b] && f_clr && !f_set) && !flags[f_b]);
        cover($past(rst && f_set) && !flags[f_b]);
    end
end endgenerate

`endif
endmodule
`default_nettype wire
