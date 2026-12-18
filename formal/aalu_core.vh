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
// Independent per-pin priority reference; lowest engine index wins.
genvar fp, fe2;
generate for (fp=0; fp<32; fp=fp+1) begin : f_pin
    wire [NUM_ENGINES-1:0] drives, values;
    for (fe2=0; fe2<NUM_ENGINES; fe2=fe2+1) begin : f_driver
        wire [4:0] local_index = fp - win_base[5*fe2 +: 5];
        assign drives[fe2] = local_index<8 && engine_oe[8*fe2+local_index[2:0]];
        assign values[fe2] = engine_out[8*fe2+local_index[2:0]];
        wire lower;
        if (fe2==0) assign lower=0;
        else assign lower=|drives[fe2-1:0];
        always @(posedge clk) if (f_valid && !rst && drives[fe2] && !lower)
            assert(gpio_out[fp]==values[fe2]);
    end
    always @(posedge clk) if (f_valid) begin
        assert(gpio_oe[fp]==(!rst && |drives));
        assert(contention[fp]==(!rst && ((drives & (drives-1'b1))!=0)));
        if (rst || !(|drives)) assert(!gpio_out[fp]);
    end
end endgenerate
always @(posedge clk) if (f_valid) begin
    cover(!rst && |(f_set & f_clr));
    if (NUM_ENGINES>1) cover(!rst && |contention);
end
genvar fc;
generate for (fc=0; fc<NUM_ENGINES; fc=fc+1) begin : f_extra
    always @(posedge clk) if (f_valid) begin
        cover(rx_pop[fc]);
        if (!$past(rst) && !$past(f_wr && host_addr>=32*(fc+1) && host_addr<32*(fc+2))) begin
            assert(clkdiv_int[16*fc+:16]==$past(clkdiv_int[16*fc+:16]));
            assert(win_base[5*fc+:5]==$past(win_base[5*fc+:5]));
            assert(progbase[6*fc+:6]==$past(progbase[6*fc+:6]));
        end
    end
end endgenerate
