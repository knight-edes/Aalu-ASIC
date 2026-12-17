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
  reg [0:0] PI_host_rd_en;
  reg [0:0] PI_host_wr_en;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_rst;
  reg [7:0] PI_host_addr;
  reg [31:0] PI_gpio_in;
  reg [15:0] PI_host_wdata;
  aalu_core UUT (
    .host_rd_en(PI_host_rd_en),
    .host_wr_en(PI_host_wr_en),
    .clk(PI_clk),
    .rst(PI_rst),
    .host_addr(PI_host_addr),
    .gpio_in(PI_gpio_in),
    .host_wdata(PI_host_wdata)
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
    // UUT.$auto$async2sync.\cc:107:execute$44327  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$44019  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44025  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44283  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44289  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44295  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44301  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44307  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44313  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44319  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44325  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44331  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44337  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44343  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44349  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44355  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44361  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$44367  = 1'b1;
    UUT._witness_.anyinit_procdff_43454 = 1'b0;
    UUT._witness_.anyinit_procdff_43456 = 1'b0;
    UUT._witness_.anyinit_procdff_43458 = 1'b0;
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
    UUT.f_valid = 1'b0;
    UUT.u_irq.flags = 8'b00000000;
    UUT.u_pinmux.sync1 = 32'b00000000000000000000000000000000;
    UUT.u_pinmux.sync2 = 32'b00000000000000000000000000000000;
    UUT.u_regfile.autopull = 3'b000;
    UUT.u_regfile.autopush = 3'b000;
    UUT.u_regfile.clkdiv_frac = 24'b000000000000000000000000;
    UUT.u_regfile.clkdiv_int = 48'b000000000000000000000000000000000000000000000000;
    UUT.u_regfile.crc_align = 3'b000;
    UUT.u_regfile.crc_init = 48'b000000000000000000000000000000000000000000000000;
    UUT.u_regfile.crc_len_m1 = 12'b111111111111;
    UUT.u_regfile.crc_poly = 48'b000000000000000000000000000000000000000000000000;
    UUT.u_regfile.edge_mode = 6'b000000;
    UUT.u_regfile.edge_period = 3'b000;
    UUT.u_regfile.edge_pin = 9'b000000000;
    UUT.u_regfile.engine_en = 3'b000;
    UUT.u_regfile.in_base = 9'b000000000;
    UUT.u_regfile.in_shiftdir = 3'b000;
    UUT.u_regfile.jmp_pin = 9'b000000000;
    UUT.u_regfile.jmp_sel = 9'b000000000;
    UUT.u_regfile.line_mode = 6'b000000;
    UUT.u_regfile.match_mask = 48'b000000000000000000000000000000000000000000000000;
    UUT.u_regfile.match_val = 48'b000000000000000000000000000000000000000000000000;
    UUT.u_regfile.out_base = 9'b000000000;
    UUT.u_regfile.out_count = 12'b000000000000;
    UUT.u_regfile.out_shiftdir = 3'b000;
    UUT.u_regfile.progbase = 18'b000000000000000000;
    UUT.u_regfile.pull_thresh = 12'b000000000000;
    UUT.u_regfile.push_thresh = 12'b000000000000;
    UUT.u_regfile.set_base = 9'b000000000;
    UUT.u_regfile.set_count = 9'b000000000;
    UUT.u_regfile.side_en = 3'b000;
    UUT.u_regfile.side_pindir = 3'b000;
    UUT.u_regfile.sideset_base = 9'b000000000;
    UUT.u_regfile.sideset_count = 9'b000000000;
    UUT.u_regfile.status_n = 9'b000000000;
    UUT.u_regfile.status_sel = 3'b000;
    UUT.u_regfile.stuff_limit = 9'b000000000;
    UUT.u_regfile.stuff_mode = 3'b000;
    UUT.u_regfile.stuff_pol = 3'b000;
    UUT.u_regfile.win_base = 15'b000000000000000;
    UUT.u_regfile.wrap_bottom = 15'b000000000000000;
    UUT.u_regfile.wrap_top = 15'b000000000000000;
    UUT.\engines[0] .u_engine.rx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.\engines[0] .u_engine.tx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.\engines[1] .u_engine.rx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.\engines[1] .u_engine.tx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.\engines[2] .u_engine.rx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.\engines[2] .u_engine.tx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.u_imem.mem[6'b000000] = 16'b0111111110110000;

    // state 0
    PI_host_rd_en = 1'b0;
    PI_host_wr_en = 1'b0;
    PI_rst = 1'b1;
    PI_host_addr = 8'b00000000;
    PI_gpio_in = 32'b00000000000000000000000000000000;
    PI_host_wdata = 16'b0000000000000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b1;
      PI_rst <= 1'b0;
      PI_host_addr <= 8'b01010011;
      PI_gpio_in <= 32'b00000000111111100000000011111111;
      PI_host_wdata <= 16'b0000000000000000;
    end

    // state 2
    if (cycle == 1) begin
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b1;
      PI_rst <= 1'b0;
      PI_host_addr <= 8'b01010011;
      PI_gpio_in <= 32'b00000000000000000000000011111111;
      PI_host_wdata <= 16'b0000000011100010;
    end

    // state 3
    if (cycle == 2) begin
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b1;
      PI_rst <= 1'b0;
      PI_host_addr <= 8'b01010011;
      PI_gpio_in <= 32'b00000000000000000000000011111110;
      PI_host_wdata <= 16'b0000000000010000;
    end

    // state 4
    if (cycle == 3) begin
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b1;
      PI_rst <= 1'b0;
      PI_host_addr <= 8'b01010011;
      PI_gpio_in <= 32'b00000000000000100000000001000000;
      PI_host_wdata <= 16'b0000000000000000;
    end

    // state 5
    if (cycle == 4) begin
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b1;
      PI_rst <= 1'b0;
      PI_host_addr <= 8'b01010011;
      PI_gpio_in <= 32'b00000000000000000000000000000000;
      PI_host_wdata <= 16'b1111111111100000;
    end

    // state 6
    if (cycle == 5) begin
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b1;
      PI_rst <= 1'b0;
      PI_host_addr <= 8'b00000110;
      PI_gpio_in <= 32'b00000000000000000000000000000000;
      PI_host_wdata <= 16'b0000000000000000;
    end

    genclock <= cycle < 6;
    cycle <= cycle + 1;
  end
endmodule
