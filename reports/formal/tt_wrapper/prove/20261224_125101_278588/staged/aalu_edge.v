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
endmodule
`default_nettype wire
