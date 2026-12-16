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
endmodule
`default_nettype wire
