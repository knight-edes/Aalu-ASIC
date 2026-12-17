`ifndef VERILATOR
module testbench;
  reg [4095:0] vcdfile;
  reg clock;
`else
module testbench(input clock, output reg genclock);
  initial genclock = 1;
`endif
  reg genclock = 1;
  reg [31:0] cycle = 0;
  reg [7:0] PI_host_addr;
  reg [31:0] PI_gpio_in;
  reg [0:0] PI_host_rd_en;
  reg [0:0] PI_host_wr_en;
  reg [15:0] PI_host_wdata;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_rst;
  aalu_core UUT (
    .host_addr(PI_host_addr),
    .gpio_in(PI_gpio_in),
    .host_rd_en(PI_host_rd_en),
    .host_wr_en(PI_host_wr_en),
    .host_wdata(PI_host_wdata),
    .clk(PI_clk),
    .rst(PI_rst)
  );
`ifndef VERILATOR
  initial begin
    if ($value$plusargs("vcd=%s", vcdfile)) begin
      $dumpfile(vcdfile);
      $dumpvars(0, testbench);
    end
    #5 clock = 0;
    while (genclock) begin
      #5 clock = 0;
      #5 clock = 1;
    end
  end
`endif
  initial begin
`ifndef VERILATOR
    #1;
`endif
    // UUT.$auto$async2sync.\cc:107:execute$64640  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$62826  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$62832  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63174  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63180  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63186  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63192  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63198  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63204  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63210  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63216  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63222  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63228  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63234  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63240  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63246  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63252  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63258  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63264  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63270  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63276  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63282  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$63288  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$64638  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$64644  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$64650  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$64656  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$64662  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$64668  = 1'b1;
    UUT._witness_.anyinit_procdff_62004 = 1'b0;
    UUT._witness_.anyinit_procdff_62006 = 1'b0;
    UUT._witness_.anyinit_procdff_62008 = 1'b0;
    UUT._witness_.anyinit_procdff_62010 = 1'b0;
    UUT.\engines[0] .u_engine.delay_cnt = 5'b00000;
    UUT.\engines[0] .u_engine.divider.acc = 8'b00000000;
    UUT.\engines[0] .u_engine.divider.count = 17'b00000000000000000;
    UUT.\engines[0] .u_engine.divider.tick_ge = 1'b0;
    UUT.\engines[0] .u_engine.edge_unit.counter = 16'b0000000000000000;
    UUT.\engines[0] .u_engine.edge_unit.flag = 1'b0;
    UUT.\engines[0] .u_engine.edge_unit.prev = 1'b0;
    UUT.\engines[0] .u_engine.edge_unit.stamp = 16'b0000000000000000;
    UUT.\engines[0] .u_engine.exec_pend = 1'b0;
    UUT.\engines[0] .u_engine.ir = 16'b0000000000000000;
    UUT.\engines[0] .u_engine.irq_hold = 1'b0;
    UUT.\engines[0] .u_engine.isr = 16'b0000000000000000;
    UUT.\engines[0] .u_engine.isr_cnt = 5'b00000;
    UUT.\engines[0] .u_engine.osr = 16'b0000000000000000;
    UUT.\engines[0] .u_engine.osr_cnt = 5'b00000;
    UUT.\engines[0] .u_engine.pc = 5'b00000;
    UUT.\engines[0] .u_engine.pins_oe = 8'b00000000;
    UUT.\engines[0] .u_engine.pins_out = 8'b00000000;
    UUT.\engines[0] .u_engine.refetch = 1'b0;
    UUT.\engines[0] .u_engine.rx_fifo.level = 3'b000;
    UUT.\engines[0] .u_engine.rx_fifo.rd = 2'b00;
    UUT.\engines[0] .u_engine.rx_fifo.wr = 2'b00;
    UUT.\engines[0] .u_engine.toolkit.crc = 16'b0000000000000000;
    UUT.\engines[0] .u_engine.toolkit.crc_en = 1'b0;
    UUT.\engines[0] .u_engine.toolkit.last_bit = 1'b0;
    UUT.\engines[0] .u_engine.toolkit.line_en = 1'b0;
    UUT.\engines[0] .u_engine.toolkit.line_st = 1'b0;
    UUT.\engines[0] .u_engine.toolkit.run = 4'b0000;
    UUT.\engines[0] .u_engine.toolkit.stuff_en = 1'b0;
    UUT.\engines[0] .u_engine.toolkit.stuff_err = 1'b0;
    UUT.\engines[0] .u_engine.tx_fifo.level = 3'b000;
    UUT.\engines[0] .u_engine.tx_fifo.rd = 2'b00;
    UUT.\engines[0] .u_engine.tx_fifo.wr = 2'b00;
    UUT.\engines[0] .u_engine.x = 16'b0000000000000000;
    UUT.\engines[0] .u_engine.y = 16'b0000000000000000;
    UUT.\engines[1] .u_engine.delay_cnt = 5'b00000;
    UUT.\engines[1] .u_engine.divider.acc = 8'b00000000;
    UUT.\engines[1] .u_engine.divider.count = 17'b00000000000000000;
    UUT.\engines[1] .u_engine.divider.tick_ge = 1'b0;
    UUT.\engines[1] .u_engine.edge_unit.counter = 16'b0000000000000000;
    UUT.\engines[1] .u_engine.edge_unit.flag = 1'b0;
    UUT.\engines[1] .u_engine.edge_unit.prev = 1'b0;
    UUT.\engines[1] .u_engine.edge_unit.stamp = 16'b0000000000000000;
    UUT.\engines[1] .u_engine.exec_pend = 1'b0;
    UUT.\engines[1] .u_engine.ir = 16'b0000000000000000;
    UUT.\engines[1] .u_engine.irq_hold = 1'b0;
    UUT.\engines[1] .u_engine.isr = 16'b0000000000000000;
    UUT.\engines[1] .u_engine.isr_cnt = 5'b00000;
    UUT.\engines[1] .u_engine.osr = 16'b0000000000000000;
    UUT.\engines[1] .u_engine.osr_cnt = 5'b00000;
    UUT.\engines[1] .u_engine.pc = 5'b00000;
    UUT.\engines[1] .u_engine.pins_oe = 8'b00000000;
    UUT.\engines[1] .u_engine.pins_out = 8'b00000000;
    UUT.\engines[1] .u_engine.refetch = 1'b0;
    UUT.\engines[1] .u_engine.rx_fifo.level = 3'b000;
    UUT.\engines[1] .u_engine.rx_fifo.rd = 2'b00;
    UUT.\engines[1] .u_engine.rx_fifo.wr = 2'b00;
    UUT.\engines[1] .u_engine.toolkit.crc = 16'b0000000000000000;
    UUT.\engines[1] .u_engine.toolkit.crc_en = 1'b0;
    UUT.\engines[1] .u_engine.toolkit.last_bit = 1'b0;
    UUT.\engines[1] .u_engine.toolkit.line_en = 1'b0;
    UUT.\engines[1] .u_engine.toolkit.line_st = 1'b0;
    UUT.\engines[1] .u_engine.toolkit.run = 4'b0000;
    UUT.\engines[1] .u_engine.toolkit.stuff_en = 1'b0;
    UUT.\engines[1] .u_engine.toolkit.stuff_err = 1'b0;
    UUT.\engines[1] .u_engine.tx_fifo.level = 3'b000;
    UUT.\engines[1] .u_engine.tx_fifo.rd = 2'b00;
    UUT.\engines[1] .u_engine.tx_fifo.wr = 2'b00;
    UUT.\engines[1] .u_engine.x = 16'b0000000000000000;
    UUT.\engines[1] .u_engine.y = 16'b0000000000000000;
    UUT.\engines[2] .u_engine.delay_cnt = 5'b00000;
    UUT.\engines[2] .u_engine.divider.acc = 8'b00000000;
    UUT.\engines[2] .u_engine.divider.count = 17'b00000000000000000;
    UUT.\engines[2] .u_engine.divider.tick_ge = 1'b0;
    UUT.\engines[2] .u_engine.edge_unit.counter = 16'b0000000000000000;
    UUT.\engines[2] .u_engine.edge_unit.flag = 1'b0;
    UUT.\engines[2] .u_engine.edge_unit.prev = 1'b0;
    UUT.\engines[2] .u_engine.edge_unit.stamp = 16'b0000000000000000;
    UUT.\engines[2] .u_engine.exec_pend = 1'b0;
    UUT.\engines[2] .u_engine.ir = 16'b0000000000000000;
    UUT.\engines[2] .u_engine.irq_hold = 1'b0;
    UUT.\engines[2] .u_engine.isr = 16'b0000000000000000;
    UUT.\engines[2] .u_engine.isr_cnt = 5'b00000;
    UUT.\engines[2] .u_engine.osr = 16'b0000000000000000;
    UUT.\engines[2] .u_engine.osr_cnt = 5'b00000;
    UUT.\engines[2] .u_engine.pc = 5'b00000;
    UUT.\engines[2] .u_engine.pins_oe = 8'b00000000;
    UUT.\engines[2] .u_engine.pins_out = 8'b00000000;
    UUT.\engines[2] .u_engine.refetch = 1'b0;
    UUT.\engines[2] .u_engine.rx_fifo.level = 3'b000;
    UUT.\engines[2] .u_engine.rx_fifo.rd = 2'b00;
    UUT.\engines[2] .u_engine.rx_fifo.wr = 2'b00;
    UUT.\engines[2] .u_engine.toolkit.crc = 16'b0000000000000000;
    UUT.\engines[2] .u_engine.toolkit.crc_en = 1'b0;
    UUT.\engines[2] .u_engine.toolkit.last_bit = 1'b0;
    UUT.\engines[2] .u_engine.toolkit.line_en = 1'b0;
    UUT.\engines[2] .u_engine.toolkit.line_st = 1'b0;
    UUT.\engines[2] .u_engine.toolkit.run = 4'b0000;
    UUT.\engines[2] .u_engine.toolkit.stuff_en = 1'b0;
    UUT.\engines[2] .u_engine.toolkit.stuff_err = 1'b0;
    UUT.\engines[2] .u_engine.tx_fifo.level = 3'b000;
    UUT.\engines[2] .u_engine.tx_fifo.rd = 2'b00;
    UUT.\engines[2] .u_engine.tx_fifo.wr = 2'b00;
    UUT.\engines[2] .u_engine.x = 16'b0000000000000000;
    UUT.\engines[2] .u_engine.y = 16'b0000000000000000;
    UUT.\engines[3] .u_engine.delay_cnt = 5'b00000;
    UUT.\engines[3] .u_engine.divider.acc = 8'b00000000;
    UUT.\engines[3] .u_engine.divider.count = 17'b00000000000000000;
    UUT.\engines[3] .u_engine.divider.tick_ge = 1'b0;
    UUT.\engines[3] .u_engine.edge_unit.counter = 16'b0000000000000000;
    UUT.\engines[3] .u_engine.edge_unit.flag = 1'b0;
    UUT.\engines[3] .u_engine.edge_unit.prev = 1'b0;
    UUT.\engines[3] .u_engine.edge_unit.stamp = 16'b0000000000000000;
    UUT.\engines[3] .u_engine.exec_pend = 1'b0;
    UUT.\engines[3] .u_engine.ir = 16'b0000000000000000;
    UUT.\engines[3] .u_engine.irq_hold = 1'b0;
    UUT.\engines[3] .u_engine.isr = 16'b0000000000000000;
    UUT.\engines[3] .u_engine.isr_cnt = 5'b00000;
    UUT.\engines[3] .u_engine.osr = 16'b0000000000000000;
    UUT.\engines[3] .u_engine.osr_cnt = 5'b00000;
    UUT.\engines[3] .u_engine.pc = 5'b00000;
    UUT.\engines[3] .u_engine.pins_oe = 8'b00000000;
    UUT.\engines[3] .u_engine.pins_out = 8'b00000000;
    UUT.\engines[3] .u_engine.refetch = 1'b0;
    UUT.\engines[3] .u_engine.rx_fifo.level = 3'b000;
    UUT.\engines[3] .u_engine.rx_fifo.rd = 2'b00;
    UUT.\engines[3] .u_engine.rx_fifo.wr = 2'b00;
    UUT.\engines[3] .u_engine.toolkit.crc = 16'b0000000000000000;
    UUT.\engines[3] .u_engine.toolkit.crc_en = 1'b0;
    UUT.\engines[3] .u_engine.toolkit.last_bit = 1'b0;
    UUT.\engines[3] .u_engine.toolkit.line_en = 1'b0;
    UUT.\engines[3] .u_engine.toolkit.line_st = 1'b0;
    UUT.\engines[3] .u_engine.toolkit.run = 4'b0000;
    UUT.\engines[3] .u_engine.toolkit.stuff_en = 1'b0;
    UUT.\engines[3] .u_engine.toolkit.stuff_err = 1'b0;
    UUT.\engines[3] .u_engine.tx_fifo.level = 3'b000;
    UUT.\engines[3] .u_engine.tx_fifo.rd = 2'b00;
    UUT.\engines[3] .u_engine.tx_fifo.wr = 2'b00;
    UUT.\engines[3] .u_engine.x = 16'b0000000000000000;
    UUT.\engines[3] .u_engine.y = 16'b0000000000000000;
    UUT.f_valid = 1'b0;
    UUT.u_irq.flags = 8'b00000000;
    UUT.u_pinmux.sync1 = 32'b00000000000000000000000000000000;
    UUT.u_pinmux.sync2 = 32'b00000000000000000000000000000000;
    UUT.u_regfile.autopull = 4'b0000;
    UUT.u_regfile.autopush = 4'b0000;
    UUT.u_regfile.clkdiv_frac = 32'b00000000000000000000000000000000;
    UUT.u_regfile.clkdiv_int = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    UUT.u_regfile.crc_align = 4'b0000;
    UUT.u_regfile.crc_init = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    UUT.u_regfile.crc_len_m1 = 16'b1111111111111111;
    UUT.u_regfile.crc_poly = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    UUT.u_regfile.edge_mode = 8'b00000000;
    UUT.u_regfile.edge_period = 4'b0000;
    UUT.u_regfile.edge_pin = 12'b000000000000;
    UUT.u_regfile.engine_en = 4'b0000;
    UUT.u_regfile.in_base = 12'b000000000000;
    UUT.u_regfile.in_shiftdir = 4'b0000;
    UUT.u_regfile.jmp_pin = 12'b000000000000;
    UUT.u_regfile.jmp_sel = 12'b000000000000;
    UUT.u_regfile.line_mode = 8'b00000000;
    UUT.u_regfile.match_mask = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    UUT.u_regfile.match_val = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    UUT.u_regfile.out_base = 12'b000000000000;
    UUT.u_regfile.out_count = 16'b0000000000000000;
    UUT.u_regfile.out_shiftdir = 4'b0000;
    UUT.u_regfile.progbase = 24'b000000000000000000000000;
    UUT.u_regfile.pull_thresh = 16'b0000000000000000;
    UUT.u_regfile.push_thresh = 16'b0000000000000000;
    UUT.u_regfile.set_base = 12'b000000000000;
    UUT.u_regfile.set_count = 12'b000000000000;
    UUT.u_regfile.side_en = 4'b0000;
    UUT.u_regfile.side_pindir = 4'b0000;
    UUT.u_regfile.sideset_base = 12'b000000000000;
    UUT.u_regfile.sideset_count = 12'b000000000000;
    UUT.u_regfile.status_n = 12'b000000000000;
    UUT.u_regfile.status_sel = 4'b0000;
    UUT.u_regfile.stuff_limit = 12'b000000000000;
    UUT.u_regfile.stuff_mode = 4'b0000;
    UUT.u_regfile.stuff_pol = 4'b0000;
    UUT.u_regfile.win_base = 20'b00000000000000000000;
    UUT.u_regfile.wrap_bottom = 20'b00000000000000000000;
    UUT.u_regfile.wrap_top = 20'b00000000000000000000;
    UUT.\engines[0] .u_engine.rx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.\engines[0] .u_engine.tx_fifo.mem[2'b00] = 16'b1111111111111111;
    UUT.\engines[1] .u_engine.rx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.\engines[1] .u_engine.tx_fifo.mem[2'b00] = 16'b1111111111111111;
    UUT.\engines[2] .u_engine.rx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.\engines[2] .u_engine.tx_fifo.mem[2'b00] = 16'b1111111111111111;
    UUT.\engines[3] .u_engine.rx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.\engines[3] .u_engine.tx_fifo.mem[2'b00] = 16'b0000000000100001;
    UUT.u_imem.mem[6'b000000] = 16'b1001111110010000;

    // state 0
    PI_host_addr = 8'b00000000;
    PI_gpio_in = 32'b00000000000000000000000000000000;
    PI_host_rd_en = 1'b0;
    PI_host_wr_en = 1'b0;
    PI_host_wdata = 16'b0000000000000000;
    PI_rst = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_host_addr <= 8'b00110011;
      PI_gpio_in <= 32'b00000000111111110000000011111110;
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b1;
      PI_host_wdata <= 16'b0000000000100000;
      PI_rst <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_host_addr <= 8'b00110011;
      PI_gpio_in <= 32'b00000000000000010000000011111111;
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b1;
      PI_host_wdata <= 16'b0000000000000101;
      PI_rst <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_host_addr <= 8'b00110011;
      PI_gpio_in <= 32'b00000000000000001111111111111110;
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b1;
      PI_host_wdata <= 16'b0000000000100000;
      PI_rst <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      PI_host_addr <= 8'b00110011;
      PI_gpio_in <= 32'b00000000000000001111111100000000;
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b1;
      PI_host_wdata <= 16'b0000000000100000;
      PI_rst <= 1'b0;
    end

    // state 5
    if (cycle == 4) begin
      PI_host_addr <= 8'b00110011;
      PI_gpio_in <= 32'b00000000000000000000000000000000;
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b1;
      PI_host_wdata <= 16'b1111111111100000;
      PI_rst <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      PI_host_addr <= 8'b00000110;
      PI_gpio_in <= 32'b00000000000000000000000000000000;
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b1;
      PI_host_wdata <= 16'b0000000000000000;
      PI_rst <= 1'b0;
    end

    genclock <= cycle < 6;
    cycle <= cycle + 1;
  end
endmodule
