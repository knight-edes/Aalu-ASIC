`default_nettype none
module aalu_clkdiv (
    input wire clk, rst, en, restart, div_restart,
    input wire [15:0] div_int,
    input wire [7:0] div_frac,
    output wire tick
);
    // 17 bits allow terminal count 65536 when fractional carry adds a cycle.
    reg [16:0] count;
    reg [7:0] acc;
    reg tick_ge;
    wire [8:0] sum = {1'b0,acc} + {1'b0,div_frac};
    assign tick = en && tick_ge;
    wire [16:0] count_n = (rst || div_restart) ? 17'd0 :
        restart ? count : tick ? 17'd0 : en ? count + 1'b1 : count;
    wire [7:0] acc_n = (rst || div_restart) ? 8'd0 :
        restart ? acc : tick ? sum[7:0] : acc;
    wire [8:0] sum_n = {1'b0,acc_n} + {1'b0,div_frac};
    wire [16:0] period_n = (div_int == 0 ? 17'd65536 : {1'b0,div_int}) + sum_n[8];
    always @(posedge clk) begin
        count <= count_n;
        acc <= acc_n;
        tick_ge <= count_n >= period_n - 1'b1;
    end
endmodule
`default_nettype wire
