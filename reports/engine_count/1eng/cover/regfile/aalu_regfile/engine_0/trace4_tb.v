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
  reg [0:0] PI_rst;
  reg [31:0] PI_gpio_sync;
  reg [0:0] PI_host_rd_en;
  reg [0:0] PI_host_wr_en;
  reg [2:0] PI_tx_level;
  wire [0:0] PI_clk = clock;
  reg [31:0] PI_contention;
  reg [4:0] PI_pc_out;
  reg [15:0] PI_host_wdata;
  reg [7:0] PI_tstat;
  reg [2:0] PI_rx_level;
  reg [31:0] PI_gpio_out;
  reg [7:0] PI_host_addr;
  reg [15:0] PI_rx_rdata;
  reg [7:0] PI_irq_flags;
  reg [31:0] PI_gpio_oe;
  aalu_regfile UUT (
    .rst(PI_rst),
    .gpio_sync(PI_gpio_sync),
    .host_rd_en(PI_host_rd_en),
    .host_wr_en(PI_host_wr_en),
    .tx_level(PI_tx_level),
    .clk(PI_clk),
    .contention(PI_contention),
    .pc_out(PI_pc_out),
    .host_wdata(PI_host_wdata),
    .tstat(PI_tstat),
    .rx_level(PI_rx_level),
    .gpio_out(PI_gpio_out),
    .host_addr(PI_host_addr),
    .rx_rdata(PI_rx_rdata),
    .irq_flags(PI_irq_flags),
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
    // UUT.$auto$async2sync.\cc:107:execute$9982  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$8744  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$8750  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$9962  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$9968  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$9974  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$9980  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$9986  = 1'b1;
    UUT.autopull = 1'b0;
    UUT.autopush = 1'b0;
    UUT.clkdiv_frac = 8'b00000000;
    UUT.clkdiv_int = 16'b0000000000000000;
    UUT.crc_align = 1'b0;
    UUT.crc_init = 16'b0000000000000000;
    UUT.crc_len_m1 = 4'b0000;
    UUT.crc_poly = 16'b0000000000000000;
    UUT.edge_mode = 2'b00;
    UUT.edge_period = 1'b0;
    UUT.edge_pin = 3'b000;
    UUT.engine_en = 1'b0;
    UUT.in_base = 3'b000;
    UUT.in_shiftdir = 1'b0;
    UUT.jmp_pin = 3'b000;
    UUT.jmp_sel = 3'b000;
    UUT.line_mode = 2'b00;
    UUT.match_mask = 16'b0000000000000000;
    UUT.match_val = 16'b0000000000000000;
    UUT.out_base = 3'b000;
    UUT.out_count = 4'b0000;
    UUT.out_shiftdir = 1'b0;
    UUT.progbase = 6'b000000;
    UUT.pull_thresh = 4'b0000;
    UUT.push_thresh = 4'b0000;
    UUT.set_base = 3'b000;
    UUT.set_count = 3'b000;
    UUT.side_en = 1'b0;
    UUT.side_pindir = 1'b0;
    UUT.sideset_base = 3'b000;
    UUT.sideset_count = 3'b000;
    UUT.status_n = 3'b000;
    UUT.status_sel = 1'b0;
    UUT.stuff_limit = 3'b000;
    UUT.stuff_mode = 1'b0;
    UUT.stuff_pol = 1'b0;
    UUT.win_base = 5'b00000;
    UUT.wrap_bottom = 5'b00000;
    UUT.wrap_top = 5'b00000;

    // state 0
    PI_rst = 1'b0;
    PI_gpio_sync = 32'b00000000000000000000000000000000;
    PI_host_rd_en = 1'b0;
    PI_host_wr_en = 1'b1;
    PI_tx_level = 3'b011;
    PI_contention = 32'b00000000000000000000000000000000;
    PI_pc_out = 5'b00000;
    PI_host_wdata = 16'b0000000000000000;
    PI_tstat = 8'b00000000;
    PI_rx_level = 3'b100;
    PI_gpio_out = 32'b00000000000000000000000000000000;
    PI_host_addr = 8'b00110011;
    PI_rx_rdata = 16'b0000000000000000;
    PI_irq_flags = 8'b00000000;
    PI_gpio_oe = 32'b00000000000000000000000000000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_rst <= 1'b0;
      PI_gpio_sync <= 32'b00000000000000000000000000000000;
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b0;
      PI_tx_level <= 3'b000;
      PI_contention <= 32'b00000000000000000000000000000000;
      PI_pc_out <= 5'b00000;
      PI_host_wdata <= 16'b0000000000000000;
      PI_tstat <= 8'b00000000;
      PI_rx_level <= 3'b000;
      PI_gpio_out <= 32'b00000000000000000000000000000000;
      PI_host_addr <= 8'b00000000;
      PI_rx_rdata <= 16'b0000000000000000;
      PI_irq_flags <= 8'b00000000;
      PI_gpio_oe <= 32'b00000000000000000000000000000000;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
