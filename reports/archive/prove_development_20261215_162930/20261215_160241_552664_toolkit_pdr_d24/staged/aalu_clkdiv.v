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

`ifdef FORMAL
reg f_valid = 0;
always @(posedge clk) begin
 f_valid <= 1;
 if (!f_valid) assume(rst);
 assert(!tick || en);
 if (f_valid) begin
  if ($past(rst || div_restart)) assert(count == 0 && acc == 0);
  else if ($past(restart || !en)) begin assert(count == $past(count)); assert(acc == $past(acc)); end
  else if ($past(tick)) begin assert(count == 0); assert(acc == ($past(acc)+$past(div_frac)) % 256); end
  else begin assert(count == $past(count)+17'd1); assert(acc == $past(acc)); end
  if ($past(div_int)==1 && $past(div_frac)==0 && $past(rst || div_restart)) assert(tick == en);
  cover(tick && div_frac != 0); cover(!en && count != 0);
 end
end

`endif
endmodule
`default_nettype wire
