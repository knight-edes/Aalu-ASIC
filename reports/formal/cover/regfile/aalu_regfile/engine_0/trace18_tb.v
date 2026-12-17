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
  reg [11:0] PI_tx_level;
  reg [31:0] PI_gpio_oe;
  reg [15:0] PI_host_wdata;
  reg [63:0] PI_rx_rdata;
  reg [31:0] PI_contention;
  reg [11:0] PI_rx_level;
  reg [0:0] PI_host_wr_en;
  wire [0:0] PI_clk = clock;
  reg [31:0] PI_tstat;
  reg [31:0] PI_gpio_sync;
  reg [19:0] PI_pc_out;
  reg [7:0] PI_host_addr;
  reg [7:0] PI_irq_flags;
  reg [0:0] PI_rst;
  reg [0:0] PI_host_rd_en;
  reg [31:0] PI_gpio_out;
  aalu_regfile UUT (
    .tx_level(PI_tx_level),
    .gpio_oe(PI_gpio_oe),
    .host_wdata(PI_host_wdata),
    .rx_rdata(PI_rx_rdata),
    .contention(PI_contention),
    .rx_level(PI_rx_level),
    .host_wr_en(PI_host_wr_en),
    .clk(PI_clk),
    .tstat(PI_tstat),
    .gpio_sync(PI_gpio_sync),
    .pc_out(PI_pc_out),
    .host_addr(PI_host_addr),
    .irq_flags(PI_irq_flags),
    .rst(PI_rst),
    .host_rd_en(PI_host_rd_en),
    .gpio_out(PI_gpio_out)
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
    // UUT.$auto$async2sync.\cc:107:execute$30766  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$25964  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$25970  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30710  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30716  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30722  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30728  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30734  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30740  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30746  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30752  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30758  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30764  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30770  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30776  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30782  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30788  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30794  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30800  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30806  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30812  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30818  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$30824  = 1'b1;
    UUT.autopull = 4'b0000;
    UUT.autopush = 4'b0000;
    UUT.clkdiv_frac = 32'b00000000000000000000000000000000;
    UUT.clkdiv_int = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    UUT.crc_align = 4'b0000;
    UUT.crc_init = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    UUT.crc_len_m1 = 16'b0000000000000000;
    UUT.crc_poly = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    UUT.edge_mode = 8'b00000000;
    UUT.edge_period = 4'b0000;
    UUT.edge_pin = 12'b000000000000;
    UUT.engine_en = 4'b0000;
    UUT.in_base = 12'b000000000000;
    UUT.in_shiftdir = 4'b0000;
    UUT.jmp_pin = 12'b000000000000;
    UUT.jmp_sel = 12'b000000000000;
    UUT.line_mode = 8'b00000000;
    UUT.match_mask = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    UUT.match_val = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    UUT.out_base = 12'b000000000000;
    UUT.out_count = 16'b0000000000000000;
    UUT.out_shiftdir = 4'b0000;
    UUT.progbase = 24'b000000000000000000000000;
    UUT.pull_thresh = 16'b0000000000000000;
    UUT.push_thresh = 16'b0000000000000000;
    UUT.set_base = 12'b000000000000;
    UUT.set_count = 12'b000000000000;
    UUT.side_en = 4'b0000;
    UUT.side_pindir = 4'b0000;
    UUT.sideset_base = 12'b000000000000;
    UUT.sideset_count = 12'b000000000000;
    UUT.status_n = 12'b000000000000;
    UUT.status_sel = 4'b0000;
    UUT.stuff_limit = 12'b000000000000;
    UUT.stuff_mode = 4'b0000;
    UUT.stuff_pol = 4'b0000;
    UUT.win_base = 20'b00000000000000000000;
    UUT.wrap_bottom = 20'b00000000000000000000;
    UUT.wrap_top = 20'b00000000000000000000;

    // state 0
    PI_tx_level = 12'b011011011011;
    PI_gpio_oe = 32'b00000000000000000000000000000000;
    PI_host_wdata = 16'b0000000000000000;
    PI_rx_rdata = 64'b0000000000000000000000000000000000000000000000000000000000000000;
    PI_contention = 32'b00000000000000000000000000000000;
    PI_rx_level = 12'b100100100100;
    PI_host_wr_en = 1'b0;
    PI_tstat = 32'b00000000000000000000000000000000;
    PI_gpio_sync = 32'b00000000000000000000000000000000;
    PI_pc_out = 20'b00000000000000000000;
    PI_host_addr = 8'b00110100;
    PI_irq_flags = 8'b00000000;
    PI_rst = 1'b0;
    PI_host_rd_en = 1'b1;
    PI_gpio_out = 32'b00000000000000000000000000000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_tx_level <= 12'b000000000000;
      PI_gpio_oe <= 32'b00000000000000000000000000000000;
      PI_host_wdata <= 16'b0000000000000000;
      PI_rx_rdata <= 64'b0000000000000000000000000000000000000000000000000000000000000000;
      PI_contention <= 32'b00000000000000000000000000000000;
      PI_rx_level <= 12'b000000000000;
      PI_host_wr_en <= 1'b0;
      PI_tstat <= 32'b00000000000000000000000000000000;
      PI_gpio_sync <= 32'b00000000000000000000000000000000;
      PI_pc_out <= 20'b00000000000000000000;
      PI_host_addr <= 8'b00000000;
      PI_irq_flags <= 8'b00000000;
      PI_rst <= 1'b0;
      PI_host_rd_en <= 1'b0;
      PI_gpio_out <= 32'b00000000000000000000000000000000;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
