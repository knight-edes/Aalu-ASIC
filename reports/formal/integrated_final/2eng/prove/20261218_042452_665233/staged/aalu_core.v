`default_nettype none
// Structural core; engine zero occupies least significant packed slice.
module aalu_core #(parameter integer NUM_ENGINES=2)(
    input wire  clk,
    input wire  rst,
    input wire  host_wr_en,
    input wire  host_rd_en,
    input wire [7:0] host_addr,
    input wire [15:0] host_wdata,
    output wire [15:0] host_rdata,
    output wire  host_ready,
    output wire  host_error,
    input wire [31:0] gpio_in,
    output wire [31:0] gpio_out,
    output wire [31:0] gpio_oe
);
    wire [NUM_ENGINES-1:0] engine_en;
    wire [1*NUM_ENGINES-1:0] engine_restart;
    wire [1*NUM_ENGINES-1:0] div_restart;
    wire [1*NUM_ENGINES-1:0] fifo_flush;
    wire [1*NUM_ENGINES-1:0] tx_push;
    wire [1*NUM_ENGINES-1:0] rx_pop;
    wire [1*NUM_ENGINES-1:0] force_valid;
    wire [16*NUM_ENGINES-1:0] tx_wdata;
    wire [16*NUM_ENGINES-1:0] force_instr;
    wire [16*NUM_ENGINES-1:0] clkdiv_int;
    wire [8*NUM_ENGINES-1:0] clkdiv_frac;
    wire [5*NUM_ENGINES-1:0] wrap_bottom;
    wire [5*NUM_ENGINES-1:0] wrap_top;
    wire [3*NUM_ENGINES-1:0] jmp_sel;
    wire [1*NUM_ENGINES-1:0] autopush;
    wire [1*NUM_ENGINES-1:0] autopull;
    wire [1*NUM_ENGINES-1:0] in_shiftdir;
    wire [1*NUM_ENGINES-1:0] out_shiftdir;
    wire [4*NUM_ENGINES-1:0] push_thresh;
    wire [4*NUM_ENGINES-1:0] pull_thresh;
    wire [3*NUM_ENGINES-1:0] out_base;
    wire [4*NUM_ENGINES-1:0] out_count;
    wire [3*NUM_ENGINES-1:0] set_base;
    wire [3*NUM_ENGINES-1:0] set_count;
    wire [3*NUM_ENGINES-1:0] sideset_base;
    wire [3*NUM_ENGINES-1:0] sideset_count;
    wire [1*NUM_ENGINES-1:0] side_en;
    wire [1*NUM_ENGINES-1:0] side_pindir;
    wire [3*NUM_ENGINES-1:0] in_base;
    wire [3*NUM_ENGINES-1:0] jmp_pin;
    wire [6*NUM_ENGINES-1:0] progbase;
    wire [5*NUM_ENGINES-1:0] win_base;
    wire [4*NUM_ENGINES-1:0] crc_len_m1;
    wire [1*NUM_ENGINES-1:0] crc_align;
    wire [16*NUM_ENGINES-1:0] crc_poly;
    wire [16*NUM_ENGINES-1:0] crc_init;
    wire [2*NUM_ENGINES-1:0] line_mode;
    wire [3*NUM_ENGINES-1:0] stuff_limit;
    wire [1*NUM_ENGINES-1:0] stuff_mode;
    wire [1*NUM_ENGINES-1:0] stuff_pol;
    wire [3*NUM_ENGINES-1:0] edge_pin;
    wire [2*NUM_ENGINES-1:0] edge_mode;
    wire [1*NUM_ENGINES-1:0] edge_period;
    wire [16*NUM_ENGINES-1:0] match_val;
    wire [16*NUM_ENGINES-1:0] match_mask;
    wire [3*NUM_ENGINES-1:0] status_n;
    wire [1*NUM_ENGINES-1:0] status_sel;
    wire [7:0] host_irq_set;
    wire [7:0] host_irq_clr;
    wire  imem_wr_en;
    wire [5:0] imem_wr_addr;
    wire [15:0] imem_wr_data;
    wire [7:0] irq_flags;
    wire [31:0] gpio_sync;
    wire [31:0] contention;
    wire [16*NUM_ENGINES-1:0] rx_rdata;
    wire [3*NUM_ENGINES-1:0] tx_level;
    wire [3*NUM_ENGINES-1:0] rx_level;
    wire [5*NUM_ENGINES-1:0] pc_out;
    wire [8*NUM_ENGINES-1:0] tstat;
    wire [6*NUM_ENGINES-1:0] fetch_addr;
    wire [16*NUM_ENGINES-1:0] fetch_data;
    wire [8*NUM_ENGINES-1:0] engine_in;
    wire [8*NUM_ENGINES-1:0] engine_out;
    wire [8*NUM_ENGINES-1:0] engine_oe;
    wire [8*NUM_ENGINES-1:0] engine_set;
    wire [8*NUM_ENGINES-1:0] engine_clr;
    aalu_regfile #(.NUM_ENGINES(NUM_ENGINES)) u_regfile (
        .clk(clk),
        .rst(rst),
        .host_wr_en(host_wr_en),
        .host_rd_en(host_rd_en),
        .host_addr(host_addr),
        .host_wdata(host_wdata),
        .host_rdata(host_rdata),
        .host_ready(host_ready),
        .host_error(host_error),
        .engine_en(engine_en),
        .engine_restart(engine_restart),
        .div_restart(div_restart),
        .fifo_flush(fifo_flush),
        .tx_push(tx_push),
        .rx_pop(rx_pop),
        .force_valid(force_valid),
        .tx_wdata(tx_wdata),
        .force_instr(force_instr),
        .clkdiv_int(clkdiv_int),
        .clkdiv_frac(clkdiv_frac),
        .wrap_bottom(wrap_bottom),
        .wrap_top(wrap_top),
        .jmp_sel(jmp_sel),
        .autopush(autopush),
        .autopull(autopull),
        .in_shiftdir(in_shiftdir),
        .out_shiftdir(out_shiftdir),
        .push_thresh(push_thresh),
        .pull_thresh(pull_thresh),
        .out_base(out_base),
        .out_count(out_count),
        .set_base(set_base),
        .set_count(set_count),
        .sideset_base(sideset_base),
        .sideset_count(sideset_count),
        .side_en(side_en),
        .side_pindir(side_pindir),
        .in_base(in_base),
        .jmp_pin(jmp_pin),
        .progbase(progbase),
        .win_base(win_base),
        .crc_len_m1(crc_len_m1),
        .crc_align(crc_align),
        .crc_poly(crc_poly),
        .crc_init(crc_init),
        .line_mode(line_mode),
        .stuff_limit(stuff_limit),
        .stuff_mode(stuff_mode),
        .stuff_pol(stuff_pol),
        .edge_pin(edge_pin),
        .edge_mode(edge_mode),
        .edge_period(edge_period),
        .match_val(match_val),
        .match_mask(match_mask),
        .status_n(status_n),
        .status_sel(status_sel),
        .host_irq_set(host_irq_set),
        .host_irq_clr(host_irq_clr),
        .imem_wr_en(imem_wr_en),
        .imem_wr_addr(imem_wr_addr),
        .imem_wr_data(imem_wr_data),
        .irq_flags(irq_flags),
        .gpio_sync(gpio_sync),
        .gpio_out(gpio_out),
        .gpio_oe(gpio_oe),
        .contention(contention),
        .rx_rdata(rx_rdata),
        .tx_level(tx_level),
        .rx_level(rx_level),
        .pc_out(pc_out),
        .tstat(tstat)
    );
    aalu_imem #(.NUM_ENGINES(NUM_ENGINES)) u_imem (
        .clk(clk),
        .wr_en(imem_wr_en),
        .wr_addr(imem_wr_addr),
        .wr_data(imem_wr_data),
        .fetch_addr(fetch_addr),
        .fetch_data(fetch_data)
    );
    aalu_irq #(.NUM_ENGINES(NUM_ENGINES)) u_irq (
        .clk(clk),
        .rst(rst),
        .engine_set(engine_set),
        .engine_clr(engine_clr),
        .host_set(host_irq_set),
        .host_clr(host_irq_clr),
        .flags(irq_flags)
    );
    aalu_pinmux #(.NUM_ENGINES(NUM_ENGINES)) u_pinmux (
        .clk(clk),
        .rst(rst),
        .win_base(win_base),
        .engine_out(engine_out),
        .engine_oe(engine_oe),
        .gpio_in(gpio_in),
        .gpio_sync(gpio_sync),
        .engine_in(engine_in),
        .gpio_out(gpio_out),
        .gpio_oe(gpio_oe),
        .contention(contention)
    );
    genvar g;
    generate for (g=0; g<NUM_ENGINES; g=g+1) begin : engines
        aalu_engine #(.ENGINE_ID(g[1:0])) u_engine (
            .clk(clk),
            .rst(rst),
            .en(engine_en[g*1 +: 1]),
            .restart(engine_restart[g*1 +: 1]),
            .div_restart(div_restart[g*1 +: 1]),
            .flush(fifo_flush[g*1 +: 1]),
            .clkdiv_int(clkdiv_int[g*16 +: 16]),
            .clkdiv_frac(clkdiv_frac[g*8 +: 8]),
            .wrap_bottom(wrap_bottom[g*5 +: 5]),
            .wrap_top(wrap_top[g*5 +: 5]),
            .side_en(side_en[g*1 +: 1]),
            .side_pindir(side_pindir[g*1 +: 1]),
            .jmp_sel(jmp_sel[g*3 +: 3]),
            .status_sel(status_sel[g*1 +: 1]),
            .autopush(autopush[g*1 +: 1]),
            .autopull(autopull[g*1 +: 1]),
            .in_shiftdir(in_shiftdir[g*1 +: 1]),
            .out_shiftdir(out_shiftdir[g*1 +: 1]),
            .push_thresh(push_thresh[g*4 +: 4]),
            .pull_thresh(pull_thresh[g*4 +: 4]),
            .status_n(status_n[g*3 +: 3]),
            .out_base(out_base[g*3 +: 3]),
            .out_count(out_count[g*4 +: 4]),
            .set_base(set_base[g*3 +: 3]),
            .set_count(set_count[g*3 +: 3]),
            .sideset_base(sideset_base[g*3 +: 3]),
            .sideset_count(sideset_count[g*3 +: 3]),
            .in_base(in_base[g*3 +: 3]),
            .jmp_pin(jmp_pin[g*3 +: 3]),
            .progbase(progbase[g*6 +: 6]),
            .crc_len_m1(crc_len_m1[g*4 +: 4]),
            .crc_align(crc_align[g*1 +: 1]),
            .line_mode(line_mode[g*2 +: 2]),
            .stuff_limit(stuff_limit[g*3 +: 3]),
            .stuff_mode(stuff_mode[g*1 +: 1]),
            .stuff_pol(stuff_pol[g*1 +: 1]),
            .edge_pin(edge_pin[g*3 +: 3]),
            .edge_period(edge_period[g*1 +: 1]),
            .edge_mode(edge_mode[g*2 +: 2]),
            .crc_poly(crc_poly[g*16 +: 16]),
            .crc_init(crc_init[g*16 +: 16]),
            .match_val(match_val[g*16 +: 16]),
            .match_mask(match_mask[g*16 +: 16]),
            .fetch_addr(fetch_addr[g*6 +: 6]),
            .imem_rdata(fetch_data[g*16 +: 16]),
            .force_valid(force_valid[g*1 +: 1]),
            .force_instr(force_instr[g*16 +: 16]),
            .tx_push(tx_push[g*1 +: 1]),
            .tx_wdata(tx_wdata[g*16 +: 16]),
            .rx_pop(rx_pop[g*1 +: 1]),
            .rx_rdata(rx_rdata[g*16 +: 16]),
            .tx_level(tx_level[g*3 +: 3]),
            .rx_level(rx_level[g*3 +: 3]),
            .win_in(engine_in[g*8 +: 8]),
            .gpio_in(gpio_sync),
            .pins_out(engine_out[g*8 +: 8]),
            .pins_oe(engine_oe[g*8 +: 8]),
            .irq_flags(irq_flags),
            .irq_set(engine_set[g*8 +: 8]),
            .irq_clr(engine_clr[g*8 +: 8]),
            .pc_out(pc_out[g*5 +: 5]),
            .tstat(tstat[g*8 +: 8])
        );
    end endgenerate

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

endmodule
`default_nettype wire
