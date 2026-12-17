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
