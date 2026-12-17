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
endmodule
`default_nettype wire
