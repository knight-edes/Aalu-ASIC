`default_nettype none
module aalu_edge #(parameter DATA_WIDTH=16) (
    input wire clk, rst, pin, period_mode, read_stamp,
    input wire [1:0] mode,
    output reg [DATA_WIDTH-1:0] stamp,
    output reg flag
);
    localparam [1:0] EDGE_RISE=1, EDGE_FALL=2, EDGE_BOTH=3;
    reg [DATA_WIDTH-1:0] counter;
    reg prev;
    wire hit = (mode == EDGE_RISE && pin && !prev) ||
               (mode == EDGE_FALL && !pin && prev) ||
               (mode == EDGE_BOTH && (pin ^ prev));
    always @(posedge clk) begin
        if (rst) begin counter <= 0; stamp <= 0; flag <= 0; prev <= 0; end
        else begin
            prev <= pin;
            counter <= counter + 1'b1;
            if (hit) begin
                stamp <= counter; flag <= 1'b1;
                if (period_mode) counter <= 1;
            end else if (read_stamp) flag <= 0;
        end
    end

`ifdef FORMAL
reg f_valid = 0;
always @(posedge clk) begin
 f_valid <= 1;
 if (!f_valid) assume(rst);
 if (f_valid) begin
  if ($past(rst)) assert(counter == 0 && stamp == 0 && !flag && !prev);
  else begin
   assert(prev == $past(pin));
   if ($past((mode==1 && pin && !prev)||(mode==2 && !pin && prev)||(mode==3 && pin!=prev))) begin
    assert(flag && stamp == $past(counter));
    if ($past(period_mode)) assert(counter == 1);
   end else begin
    assert(stamp == $past(stamp));
    assert(flag == ($past(flag) && !$past(read_stamp)));
   end
   if (!$past(hit && period_mode)) assert(counter == $past(counter)+1'b1);
  end
  cover(flag); cover(flag && read_stamp && hit);
 end
end

`endif
endmodule
`default_nettype wire
