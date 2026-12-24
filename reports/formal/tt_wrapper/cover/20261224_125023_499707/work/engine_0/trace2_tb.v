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
  reg [7:0] PI_ui_in;
  reg [0:0] PI_rst_n;
  reg [0:0] PI_ena;
  wire [0:0] PI_clk = clock;
  reg [7:0] PI_uio_in;
  tt_um_aalu UUT (
    .ui_in(PI_ui_in),
    .rst_n(PI_rst_n),
    .ena(PI_ena),
    .clk(PI_clk),
    .uio_in(PI_uio_in)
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
    // UUT.$auto$async2sync.\cc:107:execute$29934  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$29938  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$29944  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$29950  = 1'b1;
    UUT._witness_.anyinit_procdff_29430 = 2'b00;
    UUT.f_active_seen = 1'b0;
    UUT.f_deselected = 1'b0;
    UUT.f_valid = 1'b0;
    UUT.u_core.\engines[0] .u_engine.delay_cnt = 5'b00000;
    UUT.u_core.\engines[0] .u_engine.divider.acc = 8'b00000000;
    UUT.u_core.\engines[0] .u_engine.divider.count = 17'b00000000000000000;
    UUT.u_core.\engines[0] .u_engine.divider.tick_ge = 1'b0;
    UUT.u_core.\engines[0] .u_engine.edge_unit.counter = 16'b0000000000000000;
    UUT.u_core.\engines[0] .u_engine.edge_unit.flag = 1'b0;
    UUT.u_core.\engines[0] .u_engine.edge_unit.prev = 1'b0;
    UUT.u_core.\engines[0] .u_engine.edge_unit.stamp = 16'b0000000000000000;
    UUT.u_core.\engines[0] .u_engine.exec_pend = 1'b0;
    UUT.u_core.\engines[0] .u_engine.ir = 16'b0000000000000000;
    UUT.u_core.\engines[0] .u_engine.irq_hold = 1'b0;
    UUT.u_core.\engines[0] .u_engine.isr = 16'b0000000000000000;
    UUT.u_core.\engines[0] .u_engine.isr_cnt = 5'b00000;
    UUT.u_core.\engines[0] .u_engine.osr = 16'b0000000000000000;
    UUT.u_core.\engines[0] .u_engine.osr_cnt = 5'b00000;
    UUT.u_core.\engines[0] .u_engine.pc = 5'b00000;
    UUT.u_core.\engines[0] .u_engine.pins_oe = 8'b00000000;
    UUT.u_core.\engines[0] .u_engine.pins_out = 8'b00000000;
    UUT.u_core.\engines[0] .u_engine.refetch = 1'b0;
    UUT.u_core.\engines[0] .u_engine.rx_fifo.level = 3'b000;
    UUT.u_core.\engines[0] .u_engine.rx_fifo.rd = 2'b00;
    UUT.u_core.\engines[0] .u_engine.rx_fifo.wr = 2'b00;
    UUT.u_core.\engines[0] .u_engine.toolkit.crc = 16'b0000000000000000;
    UUT.u_core.\engines[0] .u_engine.toolkit.crc_en = 1'b0;
    UUT.u_core.\engines[0] .u_engine.toolkit.last_bit = 1'b0;
    UUT.u_core.\engines[0] .u_engine.toolkit.line_en = 1'b0;
    UUT.u_core.\engines[0] .u_engine.toolkit.line_st = 1'b0;
    UUT.u_core.\engines[0] .u_engine.toolkit.run = 4'b0000;
    UUT.u_core.\engines[0] .u_engine.toolkit.stuff_en = 1'b0;
    UUT.u_core.\engines[0] .u_engine.toolkit.stuff_err = 1'b0;
    UUT.u_core.\engines[0] .u_engine.tx_fifo.level = 3'b000;
    UUT.u_core.\engines[0] .u_engine.tx_fifo.rd = 2'b00;
    UUT.u_core.\engines[0] .u_engine.tx_fifo.wr = 2'b00;
    UUT.u_core.\engines[0] .u_engine.x = 16'b0000000000000000;
    UUT.u_core.\engines[0] .u_engine.y = 16'b0000000000000000;
    UUT.u_core.\engines[1] .u_engine.delay_cnt = 5'b00000;
    UUT.u_core.\engines[1] .u_engine.divider.acc = 8'b00000000;
    UUT.u_core.\engines[1] .u_engine.divider.count = 17'b00000000000000000;
    UUT.u_core.\engines[1] .u_engine.divider.tick_ge = 1'b0;
    UUT.u_core.\engines[1] .u_engine.edge_unit.counter = 16'b0000000000000000;
    UUT.u_core.\engines[1] .u_engine.edge_unit.flag = 1'b0;
    UUT.u_core.\engines[1] .u_engine.edge_unit.prev = 1'b0;
    UUT.u_core.\engines[1] .u_engine.edge_unit.stamp = 16'b0000000000000000;
    UUT.u_core.\engines[1] .u_engine.exec_pend = 1'b0;
    UUT.u_core.\engines[1] .u_engine.ir = 16'b0000000000000000;
    UUT.u_core.\engines[1] .u_engine.irq_hold = 1'b0;
    UUT.u_core.\engines[1] .u_engine.isr = 16'b0000000000000000;
    UUT.u_core.\engines[1] .u_engine.isr_cnt = 5'b00000;
    UUT.u_core.\engines[1] .u_engine.osr = 16'b0000000000000000;
    UUT.u_core.\engines[1] .u_engine.osr_cnt = 5'b00000;
    UUT.u_core.\engines[1] .u_engine.pc = 5'b00000;
    UUT.u_core.\engines[1] .u_engine.pins_oe = 8'b00000000;
    UUT.u_core.\engines[1] .u_engine.pins_out = 8'b00000000;
    UUT.u_core.\engines[1] .u_engine.refetch = 1'b0;
    UUT.u_core.\engines[1] .u_engine.rx_fifo.level = 3'b000;
    UUT.u_core.\engines[1] .u_engine.rx_fifo.rd = 2'b00;
    UUT.u_core.\engines[1] .u_engine.rx_fifo.wr = 2'b00;
    UUT.u_core.\engines[1] .u_engine.toolkit.crc = 16'b0000000000000000;
    UUT.u_core.\engines[1] .u_engine.toolkit.crc_en = 1'b0;
    UUT.u_core.\engines[1] .u_engine.toolkit.last_bit = 1'b0;
    UUT.u_core.\engines[1] .u_engine.toolkit.line_en = 1'b0;
    UUT.u_core.\engines[1] .u_engine.toolkit.line_st = 1'b0;
    UUT.u_core.\engines[1] .u_engine.toolkit.run = 4'b0000;
    UUT.u_core.\engines[1] .u_engine.toolkit.stuff_en = 1'b0;
    UUT.u_core.\engines[1] .u_engine.toolkit.stuff_err = 1'b0;
    UUT.u_core.\engines[1] .u_engine.tx_fifo.level = 3'b000;
    UUT.u_core.\engines[1] .u_engine.tx_fifo.rd = 2'b00;
    UUT.u_core.\engines[1] .u_engine.tx_fifo.wr = 2'b00;
    UUT.u_core.\engines[1] .u_engine.x = 16'b0000000000000000;
    UUT.u_core.\engines[1] .u_engine.y = 16'b0000000000000000;
    UUT.u_core.u_irq.flags = 8'b00000000;
    UUT.u_core.u_pinmux.sync1 = 32'b00000000000000000000000000000000;
    UUT.u_core.u_pinmux.sync2 = 32'b00000000000000000000000000000000;
    UUT.u_core.u_regfile.autopull = 2'b00;
    UUT.u_core.u_regfile.autopush = 2'b00;
    UUT.u_core.u_regfile.clkdiv_frac = 16'b0000000000000000;
    UUT.u_core.u_regfile.clkdiv_int = 32'b00000000000000000000000000000000;
    UUT.u_core.u_regfile.crc_align = 2'b00;
    UUT.u_core.u_regfile.crc_init = 32'b00000000000000000000000000000000;
    UUT.u_core.u_regfile.crc_len_m1 = 8'b00000000;
    UUT.u_core.u_regfile.crc_poly = 32'b00000000000000000000000000000000;
    UUT.u_core.u_regfile.edge_mode = 4'b0000;
    UUT.u_core.u_regfile.edge_period = 2'b00;
    UUT.u_core.u_regfile.edge_pin = 6'b000000;
    UUT.u_core.u_regfile.engine_en = 2'b00;
    UUT.u_core.u_regfile.in_base = 6'b000000;
    UUT.u_core.u_regfile.in_shiftdir = 2'b00;
    UUT.u_core.u_regfile.jmp_pin = 6'b000000;
    UUT.u_core.u_regfile.jmp_sel = 6'b000000;
    UUT.u_core.u_regfile.line_mode = 4'b0000;
    UUT.u_core.u_regfile.match_mask = 32'b00000000000000000000000000000000;
    UUT.u_core.u_regfile.match_val = 32'b00000000000000000000000000000000;
    UUT.u_core.u_regfile.out_base = 6'b000000;
    UUT.u_core.u_regfile.out_count = 8'b00000000;
    UUT.u_core.u_regfile.out_shiftdir = 2'b00;
    UUT.u_core.u_regfile.progbase = 12'b000000000000;
    UUT.u_core.u_regfile.pull_thresh = 8'b00000000;
    UUT.u_core.u_regfile.push_thresh = 8'b00000000;
    UUT.u_core.u_regfile.set_base = 6'b000000;
    UUT.u_core.u_regfile.set_count = 6'b000000;
    UUT.u_core.u_regfile.side_en = 2'b00;
    UUT.u_core.u_regfile.side_pindir = 2'b00;
    UUT.u_core.u_regfile.sideset_base = 6'b000000;
    UUT.u_core.u_regfile.sideset_count = 6'b000000;
    UUT.u_core.u_regfile.status_n = 6'b000000;
    UUT.u_core.u_regfile.status_sel = 2'b00;
    UUT.u_core.u_regfile.stuff_limit = 6'b000000;
    UUT.u_core.u_regfile.stuff_mode = 2'b00;
    UUT.u_core.u_regfile.stuff_pol = 2'b00;
    UUT.u_core.u_regfile.win_base = 10'b0000000000;
    UUT.u_core.u_regfile.wrap_bottom = 10'b0000000000;
    UUT.u_core.u_regfile.wrap_top = 10'b0000000000;
    UUT.u_spi.armed = 1'b0;
    UUT.u_spi.ck1 = 1'b0;
    UUT.u_spi.ck2 = 1'b0;
    UUT.u_spi.ck_prev = 1'b0;
    UUT.u_spi.command = 8'b00000000;
    UUT.u_spi.count = 6'b000000;
    UUT.u_spi.cs1 = 1'b0;
    UUT.u_spi.cs2 = 1'b0;
    UUT.u_spi.host_addr = 8'b00000000;
    UUT.u_spi.host_wdata = 16'b0000000000000000;
    UUT.u_spi.miso = 1'b0;
    UUT.u_spi.mo1 = 1'b0;
    UUT.u_spi.mo2 = 1'b0;
    UUT.u_spi.pending_read = 1'b0;
    UUT.u_spi.pending_write = 1'b0;
    UUT.u_spi.response = 16'b0000000000000000;
    UUT.u_spi.rx_shift = 16'b0000000000000000;
    UUT.u_spi.startup = 3'b000;
    UUT.u_spi.status = 8'b00000000;
    UUT.u_core.\engines[0] .u_engine.rx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.u_core.\engines[0] .u_engine.tx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.u_core.\engines[1] .u_engine.rx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.u_core.\engines[1] .u_engine.tx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.u_core.u_imem.mem[6'b000000] = 16'b0000000000000000;

    // state 0
    PI_ui_in = 8'b00000000;
    PI_rst_n = 1'b0;
    PI_ena = 1'b0;
    PI_uio_in = 8'b00000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_ui_in <= 8'b00000000;
      PI_rst_n <= 1'b1;
      PI_ena <= 1'b1;
      PI_uio_in <= 8'b00000000;
    end

    // state 2
    if (cycle == 1) begin
      PI_ui_in <= 8'b00000000;
      PI_rst_n <= 1'b1;
      PI_ena <= 1'b1;
      PI_uio_in <= 8'b00000000;
    end

    // state 3
    if (cycle == 2) begin
      PI_ui_in <= 8'b00000000;
      PI_rst_n <= 1'b1;
      PI_ena <= 1'b1;
      PI_uio_in <= 8'b00000000;
    end

    // state 4
    if (cycle == 3) begin
      PI_ui_in <= 8'b00000000;
      PI_rst_n <= 1'b1;
      PI_ena <= 1'b0;
      PI_uio_in <= 8'b00000000;
    end

    // state 5
    if (cycle == 4) begin
      PI_ui_in <= 8'b00000000;
      PI_rst_n <= 1'b1;
      PI_ena <= 1'b1;
      PI_uio_in <= 8'b00000000;
    end

    // state 6
    if (cycle == 5) begin
      PI_ui_in <= 8'b00000000;
      PI_rst_n <= 1'b1;
      PI_ena <= 1'b1;
      PI_uio_in <= 8'b00000000;
    end

    // state 7
    if (cycle == 6) begin
      PI_ui_in <= 8'b00000000;
      PI_rst_n <= 1'b1;
      PI_ena <= 1'b1;
      PI_uio_in <= 8'b00000000;
    end

    // state 8
    if (cycle == 7) begin
      PI_ui_in <= 8'b00000000;
      PI_rst_n <= 1'b0;
      PI_ena <= 1'b0;
      PI_uio_in <= 8'b00000000;
    end

    genclock <= cycle < 8;
    cycle <= cycle + 1;
  end
endmodule
