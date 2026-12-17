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
  reg [5:0] PI_rx_level;
  reg [31:0] PI_gpio_out;
  reg [15:0] PI_host_wdata;
  reg [9:0] PI_pc_out;
  reg [7:0] PI_host_addr;
  reg [7:0] PI_irq_flags;
  reg [0:0] PI_rst;
  reg [31:0] PI_contention;
  reg [31:0] PI_rx_rdata;
  reg [15:0] PI_tstat;
  wire [0:0] PI_clk = clock;
  reg [31:0] PI_gpio_sync;
  reg [5:0] PI_tx_level;
  reg [31:0] PI_gpio_oe;
  aalu_regfile UUT (
    .host_rd_en(PI_host_rd_en),
    .host_wr_en(PI_host_wr_en),
    .rx_level(PI_rx_level),
    .gpio_out(PI_gpio_out),
    .host_wdata(PI_host_wdata),
    .pc_out(PI_pc_out),
    .host_addr(PI_host_addr),
    .irq_flags(PI_irq_flags),
    .rst(PI_rst),
    .contention(PI_contention),
    .rx_rdata(PI_rx_rdata),
    .tstat(PI_tstat),
    .clk(PI_clk),
    .gpio_sync(PI_gpio_sync),
    .tx_level(PI_tx_level),
    .gpio_oe(PI_gpio_oe)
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
    // UUT.$auto$async2sync.\cc:107:execute$16878  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$14464  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$14470  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$16858  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$16864  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$16870  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$16876  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$16882  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$16888  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$16894  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$16900  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$16906  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$16912  = 1'b1;
    UUT.autopull = 2'b00;
    UUT.autopush = 2'b00;
    UUT.clkdiv_frac = 16'b0000000000000000;
    UUT.clkdiv_int = 32'b00000000000000000000000000000000;
    UUT.crc_align = 2'b00;
    UUT.crc_init = 32'b00000000000000000000000000000000;
    UUT.crc_len_m1 = 8'b00000000;
    UUT.crc_poly = 32'b00000000000000000000000000000000;
    UUT.edge_mode = 4'b0000;
    UUT.edge_period = 2'b00;
    UUT.edge_pin = 6'b000000;
    UUT.engine_en = 2'b00;
    UUT.in_base = 6'b000000;
    UUT.in_shiftdir = 2'b00;
    UUT.jmp_pin = 6'b000000;
    UUT.jmp_sel = 6'b000000;
    UUT.line_mode = 4'b0000;
    UUT.match_mask = 32'b00000000000000000000000000000000;
    UUT.match_val = 32'b00000000000000000000000000000000;
    UUT.out_base = 6'b000000;
    UUT.out_count = 8'b00000000;
    UUT.out_shiftdir = 2'b00;
    UUT.progbase = 12'b000000000000;
    UUT.pull_thresh = 8'b00000000;
    UUT.push_thresh = 8'b00000000;
    UUT.set_base = 6'b000000;
    UUT.set_count = 6'b000000;
    UUT.side_en = 2'b00;
    UUT.side_pindir = 2'b00;
    UUT.sideset_base = 6'b000000;
    UUT.sideset_count = 6'b000000;
    UUT.status_n = 6'b000000;
    UUT.status_sel = 2'b00;
    UUT.stuff_limit = 6'b000000;
    UUT.stuff_mode = 2'b00;
    UUT.stuff_pol = 2'b00;
    UUT.win_base = 10'b0000000000;
    UUT.wrap_bottom = 10'b0000000000;
    UUT.wrap_top = 10'b0000000000;

    // state 0
    PI_host_rd_en = 1'b0;
    PI_host_wr_en = 1'b1;
    PI_rx_level = 6'b100100;
    PI_gpio_out = 32'b00000000000000000000000000000000;
    PI_host_wdata = 16'b0000000000000000;
    PI_pc_out = 10'b0000000000;
    PI_host_addr = 8'b00110101;
    PI_irq_flags = 8'b00000000;
    PI_rst = 1'b0;
    PI_contention = 32'b00000000000000000000000000000000;
    PI_rx_rdata = 32'b00000000000000000000000000000000;
    PI_tstat = 16'b0000000000000000;
    PI_gpio_sync = 32'b00000000000000000000000000000000;
    PI_tx_level = 6'b011011;
    PI_gpio_oe = 32'b00000000000000000000000000000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b0;
      PI_rx_level <= 6'b000000;
      PI_gpio_out <= 32'b00000000000000000000000000000000;
      PI_host_wdata <= 16'b0000000000000000;
      PI_pc_out <= 10'b0000000000;
      PI_host_addr <= 8'b00000000;
      PI_irq_flags <= 8'b00000000;
      PI_rst <= 1'b0;
      PI_contention <= 32'b00000000000000000000000000000000;
      PI_rx_rdata <= 32'b00000000000000000000000000000000;
      PI_tstat <= 16'b0000000000000000;
      PI_gpio_sync <= 32'b00000000000000000000000000000000;
      PI_tx_level <= 6'b000000;
      PI_gpio_oe <= 32'b00000000000000000000000000000000;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
