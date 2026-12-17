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

`ifdef FORMAL
// Arbitrary fixed address; no assumptions about initial storage.
(* anyconst *) reg [5:0] f_addr;
reg f_written = 0;
reg [15:0] f_data;
always @(posedge clk) begin
    if (wr_en && wr_addr == f_addr) begin
        f_written <= 1;
        f_data <= wr_data;
    end
    if (f_written) assert(mem[f_addr] == f_data);
    cover(f_written && wr_en && wr_addr != f_addr);
    cover(f_written && f_addr == 0);
    cover(f_written && f_addr == 63);
    cover(f_written && fetch_addr == {NUM_ENGINES{f_addr}});
end
genvar f_p, f_q;
generate for (f_p=0; f_p<NUM_ENGINES; f_p=f_p+1) begin : f_read
    always @(posedge clk) begin
        assert(fetch_data[16*f_p +: 16] == mem[fetch_addr[6*f_p +: 6]]);
        if (f_written && fetch_addr[6*f_p +: 6] == f_addr)
            assert(fetch_data[16*f_p +: 16] == f_data);
        cover(f_written && fetch_addr[6*f_p +: 6] == f_addr);
    end
    for (f_q=0; f_q<f_p; f_q=f_q+1) begin : f_pair
        always @(posedge clk)
            if (fetch_addr[6*f_p +: 6] == fetch_addr[6*f_q +: 6])
                assert(fetch_data[16*f_p +: 16] == fetch_data[16*f_q +: 16]);
    end
end endgenerate

`endif
endmodule
`default_nettype wire
