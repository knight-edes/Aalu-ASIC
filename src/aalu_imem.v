`default_nettype none
// Shared 64-word instruction store. Load while engines are stopped.
// No reset on storage: host must initialize every reachable word.
module aalu_imem #(parameter NUM_ENGINES = 2) (
    input wire clk,
    input wire wr_en,
    input wire [5:0] wr_addr,
    input wire [15:0] wr_data,
    input wire [6*NUM_ENGINES-1:0] fetch_addr,
    output wire [16*NUM_ENGINES-1:0] fetch_data
);
    reg [15:0] mem [0:63];
    always @(posedge clk)
        if (wr_en) mem[wr_addr] <= wr_data;
    genvar i;
    generate for (i=0; i<NUM_ENGINES; i=i+1) begin : ports
        assign fetch_data[16*i +: 16] = mem[fetch_addr[6*i +: 6]];
    end endgenerate
endmodule
`default_nettype wire
