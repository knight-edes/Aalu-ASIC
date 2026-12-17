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
