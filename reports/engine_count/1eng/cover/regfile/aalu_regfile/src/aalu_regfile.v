`default_nettype none
module aalu_regfile #(parameter integer NUM_ENGINES=2)(
    input wire clk, rst,
    input wire host_wr_en, host_rd_en,
    input wire [7:0] host_addr,
    input wire [15:0] host_wdata,
    output reg [15:0] host_rdata,
    output wire host_ready,
    output reg host_error,
    output reg [NUM_ENGINES-1:0] engine_en,
    output reg [1*NUM_ENGINES-1:0] engine_restart,
    output reg [1*NUM_ENGINES-1:0] div_restart,
    output reg [1*NUM_ENGINES-1:0] fifo_flush,
    output reg [1*NUM_ENGINES-1:0] tx_push,
    output reg [1*NUM_ENGINES-1:0] rx_pop,
    output reg [1*NUM_ENGINES-1:0] force_valid,
    output reg [16*NUM_ENGINES-1:0] tx_wdata,
    output reg [16*NUM_ENGINES-1:0] force_instr,
    output reg [16*NUM_ENGINES-1:0] clkdiv_int,
    output reg [8*NUM_ENGINES-1:0] clkdiv_frac,
    output reg [5*NUM_ENGINES-1:0] wrap_bottom,
    output reg [5*NUM_ENGINES-1:0] wrap_top,
    output reg [3*NUM_ENGINES-1:0] jmp_sel,
    output reg [1*NUM_ENGINES-1:0] autopush,
    output reg [1*NUM_ENGINES-1:0] autopull,
    output reg [1*NUM_ENGINES-1:0] in_shiftdir,
    output reg [1*NUM_ENGINES-1:0] out_shiftdir,
    output reg [4*NUM_ENGINES-1:0] push_thresh,
    output reg [4*NUM_ENGINES-1:0] pull_thresh,
    output reg [3*NUM_ENGINES-1:0] out_base,
    output reg [4*NUM_ENGINES-1:0] out_count,
    output reg [3*NUM_ENGINES-1:0] set_base,
    output reg [3*NUM_ENGINES-1:0] set_count,
    output reg [3*NUM_ENGINES-1:0] sideset_base,
    output reg [3*NUM_ENGINES-1:0] sideset_count,
    output reg [1*NUM_ENGINES-1:0] side_en,
    output reg [1*NUM_ENGINES-1:0] side_pindir,
    output reg [3*NUM_ENGINES-1:0] in_base,
    output reg [3*NUM_ENGINES-1:0] jmp_pin,
    output reg [6*NUM_ENGINES-1:0] progbase,
    output reg [5*NUM_ENGINES-1:0] win_base,
    output reg [4*NUM_ENGINES-1:0] crc_len_m1,
    output reg [1*NUM_ENGINES-1:0] crc_align,
    output reg [16*NUM_ENGINES-1:0] crc_poly,
    output reg [16*NUM_ENGINES-1:0] crc_init,
    output reg [2*NUM_ENGINES-1:0] line_mode,
    output reg [3*NUM_ENGINES-1:0] stuff_limit,
    output reg [1*NUM_ENGINES-1:0] stuff_mode,
    output reg [1*NUM_ENGINES-1:0] stuff_pol,
    output reg [3*NUM_ENGINES-1:0] edge_pin,
    output reg [2*NUM_ENGINES-1:0] edge_mode,
    output reg [1*NUM_ENGINES-1:0] edge_period,
    output reg [16*NUM_ENGINES-1:0] match_val,
    output reg [16*NUM_ENGINES-1:0] match_mask,
    output reg [3*NUM_ENGINES-1:0] status_n,
    output reg [1*NUM_ENGINES-1:0] status_sel,
    output reg [7:0] host_irq_set, host_irq_clr,
    output reg imem_wr_en,
    output wire [5:0] imem_wr_addr,
    output wire [15:0] imem_wr_data,
    input wire [7:0] irq_flags,
    input wire [31:0] gpio_sync, gpio_out, gpio_oe, contention,
    input wire [16*NUM_ENGINES-1:0] rx_rdata,
    input wire [3*NUM_ENGINES-1:0] tx_level, rx_level,
    input wire [5*NUM_ENGINES-1:0] pc_out,
    input wire [8*NUM_ENGINES-1:0] tstat
);
    localparam [2:0] ENGINE_COUNT = NUM_ENGINES;
    assign host_ready = !rst;
    assign imem_wr_addr = host_addr[5:0];
    assign imem_wr_data = host_wdata;
    wire wr_fire = host_ready && host_wr_en && !host_rd_en && !host_error;
    wire rd_fire = host_ready && host_rd_en && !host_wr_en && !host_error;
    integer i;
    always @* begin
        i = 0;
        host_error = 0;
        host_rdata = 0;
        if (!rst && (host_wr_en || host_rd_en)) begin
            host_error = 1;
            if (!(host_wr_en && host_rd_en)) begin
                case (host_addr)
                    8'h00: begin host_error = host_wr_en; if (host_rd_en) host_rdata = 16'hAA10; end
                    8'h01: begin host_error = host_wr_en; if (host_rd_en) host_rdata = 16'h0100; end
                    8'h02: begin host_error = host_wr_en; if (host_rd_en) host_rdata = {2'b0,3'd5,4'd6,4'd4,ENGINE_COUNT}; end
                    8'h03: begin host_error = 0; if (host_rd_en) host_rdata = engine_en; end
                    8'h07: begin host_error = host_wr_en; if (host_rd_en) host_rdata = irq_flags; end
                    8'h0a: begin host_error = host_wr_en; if (host_rd_en) host_rdata = gpio_sync[0 +: 16]; end
                    8'h0b: begin host_error = host_wr_en; if (host_rd_en) host_rdata = gpio_sync[16 +: 16]; end
                    8'h0c: begin host_error = host_wr_en; if (host_rd_en) host_rdata = gpio_out[0 +: 16]; end
                    8'h0d: begin host_error = host_wr_en; if (host_rd_en) host_rdata = gpio_out[16 +: 16]; end
                    8'h0e: begin host_error = host_wr_en; if (host_rd_en) host_rdata = gpio_oe[0 +: 16]; end
                    8'h0f: begin host_error = host_wr_en; if (host_rd_en) host_rdata = gpio_oe[16 +: 16]; end
                    8'h10: begin host_error = host_wr_en; if (host_rd_en) host_rdata = contention[0 +: 16]; end
                    8'h11: begin host_error = host_wr_en; if (host_rd_en) host_rdata = contention[16 +: 16]; end
                    8'h04: host_error = !host_wr_en;
                    8'h05: host_error = !host_wr_en;
                    8'h06: host_error = !host_wr_en;
                    8'h08: host_error = !host_wr_en;
                    8'h09: host_error = !host_wr_en;
                    default: begin
                        if (host_addr >= 8'hc0) host_error = !host_wr_en;
                        for (i=0; i<NUM_ENGINES; i=i+1) begin
                            if (host_addr[7:5] == i+1) begin
                                case (host_addr[4:0])
                                    5'h00: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 16] = clkdiv_int[16*i +: 16];
                                    end end
                                    5'h01: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 8] = clkdiv_frac[8*i +: 8];
                                    end end
                                    5'h02: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 5] = wrap_bottom[5*i +: 5];
                                        host_rdata[5 +: 5] = wrap_top[5*i +: 5];
                                        host_rdata[10 +: 3] = jmp_sel[3*i +: 3];
                                    end end
                                    5'h03: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 1] = autopush[1*i +: 1];
                                        host_rdata[1 +: 1] = autopull[1*i +: 1];
                                        host_rdata[2 +: 1] = in_shiftdir[1*i +: 1];
                                        host_rdata[3 +: 1] = out_shiftdir[1*i +: 1];
                                        host_rdata[4 +: 4] = push_thresh[4*i +: 4];
                                        host_rdata[8 +: 4] = pull_thresh[4*i +: 4];
                                    end end
                                    5'h04: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 3] = out_base[3*i +: 3];
                                        host_rdata[3 +: 4] = out_count[4*i +: 4];
                                    end end
                                    5'h05: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 3] = set_base[3*i +: 3];
                                        host_rdata[3 +: 3] = set_count[3*i +: 3];
                                    end end
                                    5'h06: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 3] = sideset_base[3*i +: 3];
                                        host_rdata[3 +: 3] = sideset_count[3*i +: 3];
                                        host_rdata[6 +: 1] = side_en[1*i +: 1];
                                        host_rdata[7 +: 1] = side_pindir[1*i +: 1];
                                    end end
                                    5'h07: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 3] = in_base[3*i +: 3];
                                        host_rdata[3 +: 3] = jmp_pin[3*i +: 3];
                                    end end
                                    5'h08: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 6] = progbase[6*i +: 6];
                                    end end
                                    5'h09: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 5] = win_base[5*i +: 5];
                                    end end
                                    5'h0a: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 4] = crc_len_m1[4*i +: 4];
                                        host_rdata[4 +: 1] = crc_align[1*i +: 1];
                                    end end
                                    5'h0b: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 16] = crc_poly[16*i +: 16];
                                    end end
                                    5'h0c: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 16] = crc_init[16*i +: 16];
                                    end end
                                    5'h0d: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 2] = line_mode[2*i +: 2];
                                    end end
                                    5'h0e: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 3] = stuff_limit[3*i +: 3];
                                        host_rdata[3 +: 1] = stuff_mode[1*i +: 1];
                                        host_rdata[4 +: 1] = stuff_pol[1*i +: 1];
                                    end end
                                    5'h0f: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 3] = edge_pin[3*i +: 3];
                                        host_rdata[3 +: 2] = edge_mode[2*i +: 2];
                                        host_rdata[5 +: 1] = edge_period[1*i +: 1];
                                    end end
                                    5'h10: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 16] = match_val[16*i +: 16];
                                    end end
                                    5'h11: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 16] = match_mask[16*i +: 16];
                                    end end
                                    5'h12: begin host_error=0; if (host_rd_en) begin
                                        host_rdata[0 +: 3] = status_n[3*i +: 3];
                                        host_rdata[3 +: 1] = status_sel[1*i +: 1];
                                    end end
                                    5'h13: host_error = !host_wr_en || tx_level[3*i +: 3] >= 4;
                                    5'h14: begin host_error = !host_rd_en || rx_level[3*i +: 3] == 0; if (!host_error) host_rdata = rx_rdata[16*i +: 16]; end
                                    5'h15: host_error = !host_wr_en;
                                    5'h16: begin host_error = !host_rd_en; if (host_rd_en) host_rdata = pc_out[5*i +: 5]; end
                                    5'h17: begin
                                        host_error = !host_rd_en;
                                        if (host_rd_en) begin
                                            host_rdata[2:0] = tx_level[3*i +: 3];
                                            host_rdata[5:3] = rx_level[3*i +: 3];
                                            host_rdata[6] = tx_level[3*i +: 3] == 0;
                                            host_rdata[7] = tx_level[3*i +: 3] >= 4;
                                            host_rdata[8] = rx_level[3*i +: 3] == 0;
                                            host_rdata[9] = rx_level[3*i +: 3] >= 4;
                                        end
                                    end
                                    5'h18: begin host_error = !host_rd_en; if (host_rd_en) host_rdata = tstat[8*i +: 8]; end
                                    default: host_error = 1;
                                endcase
                            end
                        end
                    end
                endcase
            end
        end
    end
    integer j;
    always @* begin
        engine_restart=0; div_restart=0; fifo_flush=0;
        host_irq_set=0; host_irq_clr=0; imem_wr_en=0;
        tx_push=0; rx_pop=0; force_valid=0; tx_wdata=0; force_instr=0;
        if (wr_fire) begin
            case (host_addr)
                8'h04: engine_restart=host_wdata[NUM_ENGINES-1:0];
                8'h05: div_restart=host_wdata[NUM_ENGINES-1:0];
                8'h06: fifo_flush=host_wdata[NUM_ENGINES-1:0];
                8'h08: host_irq_set=host_wdata[7:0];
                8'h09: host_irq_clr=host_wdata[7:0];
                default: if (host_addr >= 8'hc0) imem_wr_en=1;
            endcase
        end
        for (j=0; j<NUM_ENGINES; j=j+1) begin
            if (host_addr[7:5] == j+1) begin
                if (wr_fire && host_addr[4:0]==5'h13) begin tx_push[j]=1; tx_wdata[16*j +: 16]=host_wdata; end
                if (wr_fire && host_addr[4:0]==5'h15) begin force_valid[j]=1; force_instr[16*j +: 16]=host_wdata; end
                if (rd_fire && host_addr[4:0]==5'h14) rx_pop[j]=1;
            end
        end
    end
    always @(posedge clk) begin
        if (rst) engine_en <= 0;
        else if (wr_fire && host_addr==8'h03) engine_en <= host_wdata[NUM_ENGINES-1:0];
    end
    genvar e;
    generate for (e=0; e<NUM_ENGINES; e=e+1) begin : config_bank
        always @(posedge clk) begin
            if (rst) begin
                clkdiv_int[16*e +: 16] <= 16'd1;
                clkdiv_frac[8*e +: 8] <= 8'd0;
                wrap_bottom[5*e +: 5] <= 5'd0;
                wrap_top[5*e +: 5] <= 5'd31;
                jmp_sel[3*e +: 3] <= 3'd0;
                autopush[1*e +: 1] <= 1'd0;
                autopull[1*e +: 1] <= 1'd0;
                in_shiftdir[1*e +: 1] <= 1'd0;
                out_shiftdir[1*e +: 1] <= 1'd0;
                push_thresh[4*e +: 4] <= 4'd0;
                pull_thresh[4*e +: 4] <= 4'd0;
                out_base[3*e +: 3] <= 3'd0;
                out_count[4*e +: 4] <= 4'd8;
                set_base[3*e +: 3] <= 3'd0;
                set_count[3*e +: 3] <= 3'd5;
                sideset_base[3*e +: 3] <= 3'd0;
                sideset_count[3*e +: 3] <= 3'd0;
                side_en[1*e +: 1] <= 1'd0;
                side_pindir[1*e +: 1] <= 1'd0;
                in_base[3*e +: 3] <= 3'd0;
                jmp_pin[3*e +: 3] <= 3'd0;
                progbase[6*e +: 6] <= 6'd0;
                win_base[5*e +: 5] <= 5'd0;
                crc_len_m1[4*e +: 4] <= 4'd15;
                crc_align[1*e +: 1] <= 1'd0;
                crc_poly[16*e +: 16] <= 16'd0;
                crc_init[16*e +: 16] <= 16'd0;
                line_mode[2*e +: 2] <= 2'd0;
                stuff_limit[3*e +: 3] <= 3'd0;
                stuff_mode[1*e +: 1] <= 1'd0;
                stuff_pol[1*e +: 1] <= 1'd0;
                edge_pin[3*e +: 3] <= 3'd0;
                edge_mode[2*e +: 2] <= 2'd0;
                edge_period[1*e +: 1] <= 1'd0;
                match_val[16*e +: 16] <= 16'd0;
                match_mask[16*e +: 16] <= 16'd0;
                status_n[3*e +: 3] <= 3'd0;
                status_sel[1*e +: 1] <= 1'd0;
            end else if (wr_fire && host_addr[7:5]==e+1) begin
                case (host_addr[4:0])
                    5'h00: begin
                        clkdiv_int[16*e +: 16] <= host_wdata[0 +: 16];
                    end
                    5'h01: begin
                        clkdiv_frac[8*e +: 8] <= host_wdata[0 +: 8];
                    end
                    5'h02: begin
                        wrap_bottom[5*e +: 5] <= host_wdata[0 +: 5];
                        wrap_top[5*e +: 5] <= host_wdata[5 +: 5];
                        jmp_sel[3*e +: 3] <= host_wdata[10 +: 3];
                    end
                    5'h03: begin
                        autopush[1*e +: 1] <= host_wdata[0 +: 1];
                        autopull[1*e +: 1] <= host_wdata[1 +: 1];
                        in_shiftdir[1*e +: 1] <= host_wdata[2 +: 1];
                        out_shiftdir[1*e +: 1] <= host_wdata[3 +: 1];
                        push_thresh[4*e +: 4] <= host_wdata[4 +: 4];
                        pull_thresh[4*e +: 4] <= host_wdata[8 +: 4];
                    end
                    5'h04: begin
                        out_base[3*e +: 3] <= host_wdata[0 +: 3];
                        out_count[4*e +: 4] <= host_wdata[3 +: 4];
                    end
                    5'h05: begin
                        set_base[3*e +: 3] <= host_wdata[0 +: 3];
                        set_count[3*e +: 3] <= host_wdata[3 +: 3];
                    end
                    5'h06: begin
                        sideset_base[3*e +: 3] <= host_wdata[0 +: 3];
                        sideset_count[3*e +: 3] <= host_wdata[3 +: 3];
                        side_en[1*e +: 1] <= host_wdata[6 +: 1];
                        side_pindir[1*e +: 1] <= host_wdata[7 +: 1];
                    end
                    5'h07: begin
                        in_base[3*e +: 3] <= host_wdata[0 +: 3];
                        jmp_pin[3*e +: 3] <= host_wdata[3 +: 3];
                    end
                    5'h08: begin
                        progbase[6*e +: 6] <= host_wdata[0 +: 6];
                    end
                    5'h09: begin
                        win_base[5*e +: 5] <= host_wdata[0 +: 5];
                    end
                    5'h0a: begin
                        crc_len_m1[4*e +: 4] <= host_wdata[0 +: 4];
                        crc_align[1*e +: 1] <= host_wdata[4 +: 1];
                    end
                    5'h0b: begin
                        crc_poly[16*e +: 16] <= host_wdata[0 +: 16];
                    end
                    5'h0c: begin
                        crc_init[16*e +: 16] <= host_wdata[0 +: 16];
                    end
                    5'h0d: begin
                        line_mode[2*e +: 2] <= host_wdata[0 +: 2];
                    end
                    5'h0e: begin
                        stuff_limit[3*e +: 3] <= host_wdata[0 +: 3];
                        stuff_mode[1*e +: 1] <= host_wdata[3 +: 1];
                        stuff_pol[1*e +: 1] <= host_wdata[4 +: 1];
                    end
                    5'h0f: begin
                        edge_pin[3*e +: 3] <= host_wdata[0 +: 3];
                        edge_mode[2*e +: 2] <= host_wdata[3 +: 2];
                        edge_period[1*e +: 1] <= host_wdata[5 +: 1];
                    end
                    5'h10: begin
                        match_val[16*e +: 16] <= host_wdata[0 +: 16];
                    end
                    5'h11: begin
                        match_mask[16*e +: 16] <= host_wdata[0 +: 16];
                    end
                    5'h12: begin
                        status_n[3*e +: 3] <= host_wdata[0 +: 3];
                        status_sel[1*e +: 1] <= host_wdata[3 +: 1];
                    end
                    default: begin end
                endcase
            end
        end
    end endgenerate

`ifdef FORMAL
reg f_valid = 0;
always @(posedge clk) f_valid <= 1;
always @(posedge clk) begin
    assert(host_ready == !rst);
    if (rst || host_error || !(host_wr_en ^ host_rd_en)) begin
        assert({engine_restart,div_restart,fifo_flush,host_irq_set,host_irq_clr,imem_wr_en,tx_push,rx_pop,force_valid} == 0);
        assert(host_rdata == 0);
    end
    if (!rst && host_wr_en && host_rd_en) assert(host_error);
    if (f_valid) begin
        if ($past(rst)) assert(engine_en == 0);
        else if ($past(host_wr_en && !host_rd_en && host_addr==8'h03)) assert(engine_en == $past(host_wdata[NUM_ENGINES-1:0]));
        else assert(engine_en == $past(engine_en));
    end
    assert(imem_wr_en == (!rst && host_wr_en && !host_rd_en && host_addr>=8'hc0));
    assert(imem_wr_addr == host_addr[5:0]);
    assert(imem_wr_data == host_wdata);
    cover(imem_wr_en && imem_wr_addr==63);
    cover(!rst && host_error && host_wr_en && host_rd_en);
end
always @(posedge clk) assert(engine_restart == ((!rst && host_wr_en && !host_rd_en && host_addr==8'h04) ? host_wdata[NUM_ENGINES-1:0] : 0));
always @(posedge clk) assert(div_restart == ((!rst && host_wr_en && !host_rd_en && host_addr==8'h05) ? host_wdata[NUM_ENGINES-1:0] : 0));
always @(posedge clk) assert(fifo_flush == ((!rst && host_wr_en && !host_rd_en && host_addr==8'h06) ? host_wdata[NUM_ENGINES-1:0] : 0));
always @(posedge clk) assert(host_irq_set == ((!rst && host_wr_en && !host_rd_en && host_addr==8'h08) ? host_wdata[8-1:0] : 0));
always @(posedge clk) assert(host_irq_clr == ((!rst && host_wr_en && !host_rd_en && host_addr==8'h09) ? host_wdata[8-1:0] : 0));
genvar fe;
generate for(fe=0;fe<NUM_ENGINES;fe=fe+1) begin : f_bank
    always @(posedge clk) begin
        if (f_valid) begin
            if ($past(rst)) assert(clkdiv_int[16*fe +: 16] == 16'd1);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+0))) assert(clkdiv_int[16*fe +: 16] == $past(host_wdata[0 +: 16]));
            else assert(clkdiv_int[16*fe +: 16] == $past(clkdiv_int[16*fe +: 16]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+0)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 16] == clkdiv_int[16*fe +: 16]);
            assert((host_rdata & 16'h0000) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(clkdiv_frac[8*fe +: 8] == 8'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+1))) assert(clkdiv_frac[8*fe +: 8] == $past(host_wdata[0 +: 8]));
            else assert(clkdiv_frac[8*fe +: 8] == $past(clkdiv_frac[8*fe +: 8]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+1)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 8] == clkdiv_frac[8*fe +: 8]);
            assert((host_rdata & 16'hff00) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(wrap_bottom[5*fe +: 5] == 5'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+2))) assert(wrap_bottom[5*fe +: 5] == $past(host_wdata[0 +: 5]));
            else assert(wrap_bottom[5*fe +: 5] == $past(wrap_bottom[5*fe +: 5]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(wrap_top[5*fe +: 5] == 5'd31);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+2))) assert(wrap_top[5*fe +: 5] == $past(host_wdata[5 +: 5]));
            else assert(wrap_top[5*fe +: 5] == $past(wrap_top[5*fe +: 5]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(jmp_sel[3*fe +: 3] == 3'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+2))) assert(jmp_sel[3*fe +: 3] == $past(host_wdata[10 +: 3]));
            else assert(jmp_sel[3*fe +: 3] == $past(jmp_sel[3*fe +: 3]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+2)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 5] == wrap_bottom[5*fe +: 5]);
            assert(host_rdata[5 +: 5] == wrap_top[5*fe +: 5]);
            assert(host_rdata[10 +: 3] == jmp_sel[3*fe +: 3]);
            assert((host_rdata & 16'he000) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(autopush[1*fe +: 1] == 1'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+3))) assert(autopush[1*fe +: 1] == $past(host_wdata[0 +: 1]));
            else assert(autopush[1*fe +: 1] == $past(autopush[1*fe +: 1]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(autopull[1*fe +: 1] == 1'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+3))) assert(autopull[1*fe +: 1] == $past(host_wdata[1 +: 1]));
            else assert(autopull[1*fe +: 1] == $past(autopull[1*fe +: 1]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(in_shiftdir[1*fe +: 1] == 1'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+3))) assert(in_shiftdir[1*fe +: 1] == $past(host_wdata[2 +: 1]));
            else assert(in_shiftdir[1*fe +: 1] == $past(in_shiftdir[1*fe +: 1]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(out_shiftdir[1*fe +: 1] == 1'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+3))) assert(out_shiftdir[1*fe +: 1] == $past(host_wdata[3 +: 1]));
            else assert(out_shiftdir[1*fe +: 1] == $past(out_shiftdir[1*fe +: 1]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(push_thresh[4*fe +: 4] == 4'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+3))) assert(push_thresh[4*fe +: 4] == $past(host_wdata[4 +: 4]));
            else assert(push_thresh[4*fe +: 4] == $past(push_thresh[4*fe +: 4]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(pull_thresh[4*fe +: 4] == 4'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+3))) assert(pull_thresh[4*fe +: 4] == $past(host_wdata[8 +: 4]));
            else assert(pull_thresh[4*fe +: 4] == $past(pull_thresh[4*fe +: 4]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+3)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 1] == autopush[1*fe +: 1]);
            assert(host_rdata[1 +: 1] == autopull[1*fe +: 1]);
            assert(host_rdata[2 +: 1] == in_shiftdir[1*fe +: 1]);
            assert(host_rdata[3 +: 1] == out_shiftdir[1*fe +: 1]);
            assert(host_rdata[4 +: 4] == push_thresh[4*fe +: 4]);
            assert(host_rdata[8 +: 4] == pull_thresh[4*fe +: 4]);
            assert((host_rdata & 16'hf000) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(out_base[3*fe +: 3] == 3'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+4))) assert(out_base[3*fe +: 3] == $past(host_wdata[0 +: 3]));
            else assert(out_base[3*fe +: 3] == $past(out_base[3*fe +: 3]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(out_count[4*fe +: 4] == 4'd8);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+4))) assert(out_count[4*fe +: 4] == $past(host_wdata[3 +: 4]));
            else assert(out_count[4*fe +: 4] == $past(out_count[4*fe +: 4]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+4)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 3] == out_base[3*fe +: 3]);
            assert(host_rdata[3 +: 4] == out_count[4*fe +: 4]);
            assert((host_rdata & 16'hff80) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(set_base[3*fe +: 3] == 3'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+5))) assert(set_base[3*fe +: 3] == $past(host_wdata[0 +: 3]));
            else assert(set_base[3*fe +: 3] == $past(set_base[3*fe +: 3]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(set_count[3*fe +: 3] == 3'd5);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+5))) assert(set_count[3*fe +: 3] == $past(host_wdata[3 +: 3]));
            else assert(set_count[3*fe +: 3] == $past(set_count[3*fe +: 3]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+5)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 3] == set_base[3*fe +: 3]);
            assert(host_rdata[3 +: 3] == set_count[3*fe +: 3]);
            assert((host_rdata & 16'hffc0) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(sideset_base[3*fe +: 3] == 3'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+6))) assert(sideset_base[3*fe +: 3] == $past(host_wdata[0 +: 3]));
            else assert(sideset_base[3*fe +: 3] == $past(sideset_base[3*fe +: 3]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(sideset_count[3*fe +: 3] == 3'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+6))) assert(sideset_count[3*fe +: 3] == $past(host_wdata[3 +: 3]));
            else assert(sideset_count[3*fe +: 3] == $past(sideset_count[3*fe +: 3]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(side_en[1*fe +: 1] == 1'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+6))) assert(side_en[1*fe +: 1] == $past(host_wdata[6 +: 1]));
            else assert(side_en[1*fe +: 1] == $past(side_en[1*fe +: 1]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(side_pindir[1*fe +: 1] == 1'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+6))) assert(side_pindir[1*fe +: 1] == $past(host_wdata[7 +: 1]));
            else assert(side_pindir[1*fe +: 1] == $past(side_pindir[1*fe +: 1]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+6)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 3] == sideset_base[3*fe +: 3]);
            assert(host_rdata[3 +: 3] == sideset_count[3*fe +: 3]);
            assert(host_rdata[6 +: 1] == side_en[1*fe +: 1]);
            assert(host_rdata[7 +: 1] == side_pindir[1*fe +: 1]);
            assert((host_rdata & 16'hff00) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(in_base[3*fe +: 3] == 3'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+7))) assert(in_base[3*fe +: 3] == $past(host_wdata[0 +: 3]));
            else assert(in_base[3*fe +: 3] == $past(in_base[3*fe +: 3]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(jmp_pin[3*fe +: 3] == 3'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+7))) assert(jmp_pin[3*fe +: 3] == $past(host_wdata[3 +: 3]));
            else assert(jmp_pin[3*fe +: 3] == $past(jmp_pin[3*fe +: 3]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+7)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 3] == in_base[3*fe +: 3]);
            assert(host_rdata[3 +: 3] == jmp_pin[3*fe +: 3]);
            assert((host_rdata & 16'hffc0) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(progbase[6*fe +: 6] == 6'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+8))) assert(progbase[6*fe +: 6] == $past(host_wdata[0 +: 6]));
            else assert(progbase[6*fe +: 6] == $past(progbase[6*fe +: 6]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+8)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 6] == progbase[6*fe +: 6]);
            assert((host_rdata & 16'hffc0) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(win_base[5*fe +: 5] == 5'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+9))) assert(win_base[5*fe +: 5] == $past(host_wdata[0 +: 5]));
            else assert(win_base[5*fe +: 5] == $past(win_base[5*fe +: 5]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+9)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 5] == win_base[5*fe +: 5]);
            assert((host_rdata & 16'hffe0) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(crc_len_m1[4*fe +: 4] == 4'd15);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+10))) assert(crc_len_m1[4*fe +: 4] == $past(host_wdata[0 +: 4]));
            else assert(crc_len_m1[4*fe +: 4] == $past(crc_len_m1[4*fe +: 4]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(crc_align[1*fe +: 1] == 1'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+10))) assert(crc_align[1*fe +: 1] == $past(host_wdata[4 +: 1]));
            else assert(crc_align[1*fe +: 1] == $past(crc_align[1*fe +: 1]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+10)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 4] == crc_len_m1[4*fe +: 4]);
            assert(host_rdata[4 +: 1] == crc_align[1*fe +: 1]);
            assert((host_rdata & 16'hffe0) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(crc_poly[16*fe +: 16] == 16'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+11))) assert(crc_poly[16*fe +: 16] == $past(host_wdata[0 +: 16]));
            else assert(crc_poly[16*fe +: 16] == $past(crc_poly[16*fe +: 16]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+11)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 16] == crc_poly[16*fe +: 16]);
            assert((host_rdata & 16'h0000) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(crc_init[16*fe +: 16] == 16'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+12))) assert(crc_init[16*fe +: 16] == $past(host_wdata[0 +: 16]));
            else assert(crc_init[16*fe +: 16] == $past(crc_init[16*fe +: 16]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+12)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 16] == crc_init[16*fe +: 16]);
            assert((host_rdata & 16'h0000) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(line_mode[2*fe +: 2] == 2'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+13))) assert(line_mode[2*fe +: 2] == $past(host_wdata[0 +: 2]));
            else assert(line_mode[2*fe +: 2] == $past(line_mode[2*fe +: 2]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+13)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 2] == line_mode[2*fe +: 2]);
            assert((host_rdata & 16'hfffc) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(stuff_limit[3*fe +: 3] == 3'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+14))) assert(stuff_limit[3*fe +: 3] == $past(host_wdata[0 +: 3]));
            else assert(stuff_limit[3*fe +: 3] == $past(stuff_limit[3*fe +: 3]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(stuff_mode[1*fe +: 1] == 1'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+14))) assert(stuff_mode[1*fe +: 1] == $past(host_wdata[3 +: 1]));
            else assert(stuff_mode[1*fe +: 1] == $past(stuff_mode[1*fe +: 1]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(stuff_pol[1*fe +: 1] == 1'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+14))) assert(stuff_pol[1*fe +: 1] == $past(host_wdata[4 +: 1]));
            else assert(stuff_pol[1*fe +: 1] == $past(stuff_pol[1*fe +: 1]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+14)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 3] == stuff_limit[3*fe +: 3]);
            assert(host_rdata[3 +: 1] == stuff_mode[1*fe +: 1]);
            assert(host_rdata[4 +: 1] == stuff_pol[1*fe +: 1]);
            assert((host_rdata & 16'hffe0) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(edge_pin[3*fe +: 3] == 3'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+15))) assert(edge_pin[3*fe +: 3] == $past(host_wdata[0 +: 3]));
            else assert(edge_pin[3*fe +: 3] == $past(edge_pin[3*fe +: 3]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(edge_mode[2*fe +: 2] == 2'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+15))) assert(edge_mode[2*fe +: 2] == $past(host_wdata[3 +: 2]));
            else assert(edge_mode[2*fe +: 2] == $past(edge_mode[2*fe +: 2]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(edge_period[1*fe +: 1] == 1'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+15))) assert(edge_period[1*fe +: 1] == $past(host_wdata[5 +: 1]));
            else assert(edge_period[1*fe +: 1] == $past(edge_period[1*fe +: 1]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+15)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 3] == edge_pin[3*fe +: 3]);
            assert(host_rdata[3 +: 2] == edge_mode[2*fe +: 2]);
            assert(host_rdata[5 +: 1] == edge_period[1*fe +: 1]);
            assert((host_rdata & 16'hffc0) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(match_val[16*fe +: 16] == 16'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+16))) assert(match_val[16*fe +: 16] == $past(host_wdata[0 +: 16]));
            else assert(match_val[16*fe +: 16] == $past(match_val[16*fe +: 16]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+16)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 16] == match_val[16*fe +: 16]);
            assert((host_rdata & 16'h0000) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(match_mask[16*fe +: 16] == 16'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+17))) assert(match_mask[16*fe +: 16] == $past(host_wdata[0 +: 16]));
            else assert(match_mask[16*fe +: 16] == $past(match_mask[16*fe +: 16]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+17)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 16] == match_mask[16*fe +: 16]);
            assert((host_rdata & 16'h0000) == 0);
        end
        if (f_valid) begin
            if ($past(rst)) assert(status_n[3*fe +: 3] == 3'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+18))) assert(status_n[3*fe +: 3] == $past(host_wdata[0 +: 3]));
            else assert(status_n[3*fe +: 3] == $past(status_n[3*fe +: 3]));
        end
        if (f_valid) begin
            if ($past(rst)) assert(status_sel[1*fe +: 1] == 1'd0);
            else if ($past(host_wr_en && !host_rd_en && host_addr == (32*(fe+1)+18))) assert(status_sel[1*fe +: 1] == $past(host_wdata[3 +: 1]));
            else assert(status_sel[1*fe +: 1] == $past(status_sel[1*fe +: 1]));
        end
        if (!rst && host_rd_en && !host_wr_en && host_addr == (32*(fe+1)+18)) begin
            assert(!host_error);
            assert(host_rdata[0 +: 3] == status_n[3*fe +: 3]);
            assert(host_rdata[3 +: 1] == status_sel[1*fe +: 1]);
            assert((host_rdata & 16'hfff0) == 0);
        end
        assert(tx_push[fe] == (!rst && host_wr_en && !host_rd_en && host_addr==32*(fe+1)+19 && tx_level[3*fe +: 3]<4));
        assert(rx_pop[fe] == (!rst && host_rd_en && !host_wr_en && host_addr==32*(fe+1)+20 && rx_level[3*fe +: 3]!=0));
        assert(force_valid[fe] == (!rst && host_wr_en && !host_rd_en && host_addr==32*(fe+1)+21));
        if (tx_push[fe]) assert(tx_wdata[16*fe +: 16]==host_wdata);
        if (force_valid[fe]) assert(force_instr[16*fe +: 16]==host_wdata);
        if (rx_pop[fe]) assert(host_rdata==rx_rdata[16*fe +: 16]);
        cover(tx_push[fe]); cover(rx_pop[fe]); cover(force_valid[fe]);
        cover(!rst && host_wr_en && !host_rd_en && host_addr==32*(fe+1)+19 && tx_level[3*fe +: 3]>=4 && host_error);
        cover(!rst && host_rd_en && !host_wr_en && host_addr==32*(fe+1)+20 && rx_level[3*fe +: 3]==0 && host_error);
    end
end endgenerate

`endif
endmodule
`default_nettype wire
