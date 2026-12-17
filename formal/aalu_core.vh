// Integrated assertions, injected only into the staged core.
reg f_valid = 0;
always @(posedge clk) begin
    f_valid <= 1;
    if (!f_valid) assume(rst);
end
wire f_wr = !rst && host_wr_en && !host_rd_en;
wire f_rd = !rst && host_rd_en && !host_wr_en;
reg [7:0] f_set, f_clr;
integer f_i;
always @* begin
    f_set = (f_wr && host_addr==8'h08) ? host_wdata[7:0] : 8'b0;
    f_clr = (f_wr && host_addr==8'h09) ? host_wdata[7:0] : 8'b0;
    for (f_i=0; f_i<NUM_ENGINES; f_i=f_i+1) begin
        f_set = f_set | engine_set[8*f_i +: 8];
        f_clr = f_clr | engine_clr[8*f_i +: 8];
    end
end
always @(posedge clk) begin
    assert(host_ready == !rst);
    assert(imem_wr_en == (f_wr && host_addr>=8'hc0));
    if (imem_wr_en) begin
        assert(imem_wr_addr==host_addr[5:0]);
        assert(imem_wr_data==host_wdata);
    end
    if (rst || host_error || (!host_wr_en && !host_rd_en)) begin
        assert(!(|{tx_push,rx_pop,force_valid,engine_restart,div_restart,fifo_flush,host_irq_set,host_irq_clr,imem_wr_en}));
    end
    if (!rst && host_wr_en && host_rd_en) assert(host_error);
    if (rst) assert(gpio_oe==0);
    if (f_valid) begin
        if ($past(rst)) begin
            assert(engine_en==0);
            assert(irq_flags==0);
        end else assert(irq_flags==(($past(irq_flags)&~$past(f_clr))|$past(f_set)));
        cover(!rst && f_wr && host_addr==8'h08 && host_wdata[0]);
        cover(!rst && f_rd && host_addr==8'h07 && irq_flags[0]);
    end
end
genvar f_e;
generate for (f_e=0; f_e<NUM_ENGINES; f_e=f_e+1) begin : f_engine
    localparam [7:0] B=32*(f_e+1);
    wire [2:0] tx=tx_level[3*f_e +: 3], rx=rx_level[3*f_e +: 3];
    always @(posedge clk) if (f_valid) begin
        assert(tx<=4 && rx<=4);
        assert(tx_push[f_e]==(f_wr && host_addr==B+8'h13 && tx<4));
        assert(rx_pop[f_e]==(f_rd && host_addr==B+8'h14 && rx!=0));
        assert(force_valid[f_e]==(f_wr && host_addr==B+8'h15));
        assert(engine_restart[f_e]==(f_wr && host_addr==8'h04 && host_wdata[f_e]));
        assert(div_restart[f_e]==(f_wr && host_addr==8'h05 && host_wdata[f_e]));
        assert(fifo_flush[f_e]==(f_wr && host_addr==8'h06 && host_wdata[f_e]));
        if (tx_push[f_e]) assert(tx_wdata[16*f_e +: 16]==host_wdata);
        if (force_valid[f_e]) assert(force_instr[16*f_e +: 16]==host_wdata);
        if (rx_pop[f_e]) begin
            assert(!host_error);
            assert(host_rdata==rx_rdata[16*f_e +: 16]);
        end
        if (f_wr && host_addr==B+8'h13 && tx==4) assert(host_error);
        if (f_rd && host_addr==B+8'h14 && rx==0) assert(host_error && host_rdata==0);
        if ($past(rst || fifo_flush[f_e])) assert(tx==0 && rx==0);
        cover(tx_push[f_e]);
        cover(f_wr && host_addr==B+8'h13 && tx==4 && host_error);
        cover(f_rd && host_addr==B+8'h14 && rx==0 && host_error);
        cover(force_valid[f_e]);
        cover($past(fifo_flush[f_e] && tx!=0) && tx==0);
    end
end endgenerate
