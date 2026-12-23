// Injected into the actual production wrapper, not a stubbed core.
// Sampled-clock proof: does not establish asynchronous pulse width or CDC MTBF.
reg f_valid = 0;
reg f_active_seen = 0;
reg f_deselected = 0;
always @(posedge clk) begin
    f_valid <= 1;
    if (!f_valid) assume(!rst_n);
    if (io_enable) f_active_seen <= 1;
    if (f_active_seen && !ena) f_deselected <= 1;
    if (f_valid) begin
        if (!$past(run_request)) assert(rst);
        if ($past(rst) && !rst) begin
            assert($past(run_request));
            assert($past(reset_pipe) == 2'b10);
            assert(gpio_oe == 0);
            assert(gpio_out == 0);
        end
        if (rst) begin
            assert(!host_rd_en && !host_wr_en && !host_ready);
            assert(uo_out == 0 && uio_out == 0 && uio_oe == 0);
        end
        cover(io_enable);
        cover(f_active_seen && !ena && rst);
        cover(f_deselected && io_enable);
    end
end
always @* begin
    if (!ena || !rst_n) assert(rst && !io_enable);
    if (!io_enable) assert(uo_out == 0 && uio_out == 0 && uio_oe == 0);
    if (ui_in[0]) assert(!uo_out[0]);
    assert(uo_out[0] == (io_enable && miso_oe && miso));
    assert(gpio_in == {14'b0,1'b0,ui_in[7],1'b0,ui_in[6],1'b0,ui_in[5],1'b0,ui_in[4],1'b0,ui_in[3],uio_in});
    assert(uio_oe == (gpio_oe[7:0] & {8{io_enable}}));
    assert(uio_out == (gpio_out[7:0] & uio_oe));
    assert(uo_out[7:1] == ({gpio_out[19],gpio_out[18],gpio_out[17],gpio_out[15],gpio_out[13],gpio_out[11],gpio_out[9]} & {gpio_oe[19],gpio_oe[18],gpio_oe[17],gpio_oe[15],gpio_oe[13],gpio_oe[11],gpio_oe[9]} & {7{io_enable}}));
end
