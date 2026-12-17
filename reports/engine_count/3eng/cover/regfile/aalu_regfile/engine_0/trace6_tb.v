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
  reg [31:0] PI_gpio_out;
  reg [31:0] PI_contention;
  reg [8:0] PI_rx_level;
  reg [31:0] PI_gpio_oe;
  reg [15:0] PI_host_wdata;
  reg [7:0] PI_irq_flags;
  reg [14:0] PI_pc_out;
  reg [7:0] PI_host_addr;
  reg [8:0] PI_tx_level;
  wire [0:0] PI_clk = clock;
  reg [31:0] PI_gpio_sync;
  reg [0:0] PI_host_rd_en;
  reg [0:0] PI_host_wr_en;
  reg [47:0] PI_rx_rdata;
  reg [23:0] PI_tstat;
  reg [0:0] PI_rst;
  aalu_regfile UUT (
    .gpio_out(PI_gpio_out),
    .contention(PI_contention),
    .rx_level(PI_rx_level),
    .gpio_oe(PI_gpio_oe),
    .host_wdata(PI_host_wdata),
    .irq_flags(PI_irq_flags),
    .pc_out(PI_pc_out),
    .host_addr(PI_host_addr),
    .tx_level(PI_tx_level),
    .clk(PI_clk),
    .gpio_sync(PI_gpio_sync),
    .host_rd_en(PI_host_rd_en),
    .host_wr_en(PI_host_wr_en),
    .rx_rdata(PI_rx_rdata),
    .tstat(PI_tstat),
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
    // UUT.$auto$async2sync.\cc:107:execute$23854  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$20246  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$20252  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23816  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23822  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23828  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23834  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23840  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23846  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23852  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23858  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23864  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23870  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23876  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23882  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23888  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23894  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$23900  = 1'b1;
    UUT.autopull = 3'b000;
    UUT.autopush = 3'b000;
    UUT.clkdiv_frac = 24'b000000000000000000000000;
    UUT.clkdiv_int = 48'b000000000000000000000000000000000000000000000000;
    UUT.crc_align = 3'b000;
    UUT.crc_init = 48'b000000000000000000000000000000000000000000000000;
    UUT.crc_len_m1 = 12'b000000000000;
    UUT.crc_poly = 48'b000000000000000000000000000000000000000000000000;
    UUT.edge_mode = 6'b000000;
    UUT.edge_period = 3'b000;
    UUT.edge_pin = 9'b000000000;
    UUT.engine_en = 3'b000;
    UUT.in_base = 9'b000000000;
    UUT.in_shiftdir = 3'b000;
    UUT.jmp_pin = 9'b000000000;
    UUT.jmp_sel = 9'b000000000;
    UUT.line_mode = 6'b000000;
    UUT.match_mask = 48'b000000000000000000000000000000000000000000000000;
    UUT.match_val = 48'b000000000000000000000000000000000000000000000000;
    UUT.out_base = 9'b000000000;
    UUT.out_count = 12'b000000000000;
    UUT.out_shiftdir = 3'b000;
    UUT.progbase = 18'b000000000000000000;
    UUT.pull_thresh = 12'b000000000000;
    UUT.push_thresh = 12'b000000000000;
    UUT.set_base = 9'b000000000;
    UUT.set_count = 9'b000000000;
    UUT.side_en = 3'b000;
    UUT.side_pindir = 3'b000;
    UUT.sideset_base = 9'b000000000;
    UUT.sideset_count = 9'b000000000;
    UUT.status_n = 9'b000000000;
    UUT.status_sel = 3'b000;
    UUT.stuff_limit = 9'b000000000;
    UUT.stuff_mode = 3'b000;
    UUT.stuff_pol = 3'b000;
    UUT.win_base = 15'b000000000000000;
    UUT.wrap_bottom = 15'b000000000000000;
    UUT.wrap_top = 15'b000000000000000;

    // state 0
    PI_gpio_out = 32'b00000000000000000000000000000000;
    PI_contention = 32'b00000000000000000000000000000000;
    PI_rx_level = 9'b000000000;
    PI_gpio_oe = 32'b00000000000000000000000000000000;
    PI_host_wdata = 16'b0000000000000000;
    PI_irq_flags = 8'b00000000;
    PI_pc_out = 15'b000000000000000;
    PI_host_addr = 8'b01110101;
    PI_tx_level = 9'b111111111;
    PI_gpio_sync = 32'b00000000000000000000000000000000;
    PI_host_rd_en = 1'b0;
    PI_host_wr_en = 1'b1;
    PI_rx_rdata = 48'b000000000000000000000000000000000000000000000000;
    PI_tstat = 24'b000000000000000000000000;
    PI_rst = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_gpio_out <= 32'b00000000000000000000000000000000;
      PI_contention <= 32'b00000000000000000000000000000000;
      PI_rx_level <= 9'b000000000;
      PI_gpio_oe <= 32'b00000000000000000000000000000000;
      PI_host_wdata <= 16'b0000000000000000;
      PI_irq_flags <= 8'b00000000;
      PI_pc_out <= 15'b000000000000000;
      PI_host_addr <= 8'b00000000;
      PI_tx_level <= 9'b000000000;
      PI_gpio_sync <= 32'b00000000000000000000000000000000;
      PI_host_rd_en <= 1'b0;
      PI_host_wr_en <= 1'b0;
      PI_rx_rdata <= 48'b000000000000000000000000000000000000000000000000;
      PI_tstat <= 24'b000000000000000000000000;
      PI_rst <= 1'b0;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
