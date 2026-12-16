`default_nettype none
module aalu_irq (
    input wire clk, rst,
    input wire [31:0] engine_set, engine_clr,
    input wire [7:0] host_set, host_clr,
    output reg [7:0] flags
);
    wire [7:0] s = engine_set[7:0] | engine_set[15:8] | engine_set[23:16] | engine_set[31:24] | host_set;
    wire [7:0] c = engine_clr[7:0] | engine_clr[15:8] | engine_clr[23:16] | engine_clr[31:24] | host_clr;
    always @(posedge clk)
        if (rst) flags <= 8'b0;
        else flags <= (flags & ~c) | s;

`ifdef FORMAL
reg f_valid = 0;
always @(posedge clk) f_valid <= 1;
genvar f_b;
generate for (f_b=0; f_b<8; f_b=f_b+1) begin : f_flag
    wire f_set = host_set[f_b] || engine_set[f_b] || engine_set[8+f_b] || engine_set[16+f_b] || engine_set[24+f_b];
    wire f_clr = host_clr[f_b] || engine_clr[f_b] || engine_clr[8+f_b] || engine_clr[16+f_b] || engine_clr[24+f_b];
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
