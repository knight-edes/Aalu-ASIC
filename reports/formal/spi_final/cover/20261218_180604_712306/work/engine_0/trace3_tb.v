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
  reg [0:0] PI_spi_sclk;
  reg [0:0] PI_host_error;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_spi_mosi;
  reg [15:0] PI_host_rdata;
  reg [0:0] PI_spi_cs_n;
  reg [0:0] PI_host_ready;
  aalu_spi UUT (
    .rst(PI_rst),
    .spi_sclk(PI_spi_sclk),
    .host_error(PI_host_error),
    .clk(PI_clk),
    .spi_mosi(PI_spi_mosi),
    .host_rdata(PI_host_rdata),
    .spi_cs_n(PI_spi_cs_n),
    .host_ready(PI_host_ready)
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
    // UUT.$auto$async2sync.\cc:107:execute$606  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$586  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$592  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$598  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$604  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$610  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$616  = 1'b1;
    UUT.armed = 1'b0;
    UUT.ck1 = 1'b0;
    UUT.ck2 = 1'b0;
    UUT.ck_prev = 1'b0;
    UUT.command = 8'b00000000;
    UUT.count = 6'b000000;
    UUT.cs1 = 1'b0;
    UUT.cs2 = 1'b0;
    UUT.f_valid = 1'b0;
    UUT.host_addr = 8'b00000000;
    UUT.host_wdata = 16'b0000000000000000;
    UUT.miso = 1'b0;
    UUT.mo1 = 1'b0;
    UUT.mo2 = 1'b0;
    UUT.pending_read = 1'b0;
    UUT.pending_write = 1'b0;
    UUT.response = 16'b0000000000000000;
    UUT.rx_shift = 16'b0000000000000000;
    UUT.startup = 3'b000;
    UUT.status = 8'b00000000;

    // state 0
    PI_rst = 1'b1;
    PI_spi_sclk = 1'b0;
    PI_host_error = 1'b0;
    PI_spi_mosi = 1'b0;
    PI_host_rdata = 16'b0000000000000000;
    PI_spi_cs_n = 1'b0;
    PI_host_ready = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b1;
      PI_host_ready <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 5
    if (cycle == 4) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 7
    if (cycle == 6) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 8
    if (cycle == 7) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 9
    if (cycle == 8) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 10
    if (cycle == 9) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 11
    if (cycle == 10) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 12
    if (cycle == 11) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 13
    if (cycle == 12) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 14
    if (cycle == 13) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 15
    if (cycle == 14) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 16
    if (cycle == 15) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b1;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 17
    if (cycle == 16) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b1;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 18
    if (cycle == 17) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b1;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 19
    if (cycle == 18) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 20
    if (cycle == 19) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 21
    if (cycle == 20) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 22
    if (cycle == 21) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b1;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 23
    if (cycle == 22) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 24
    if (cycle == 23) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b1;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 25
    if (cycle == 24) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 26
    if (cycle == 25) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 27
    if (cycle == 26) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 28
    if (cycle == 27) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 29
    if (cycle == 28) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 30
    if (cycle == 29) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 31
    if (cycle == 30) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 32
    if (cycle == 31) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 33
    if (cycle == 32) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b1;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 34
    if (cycle == 33) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 35
    if (cycle == 34) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b1;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 36
    if (cycle == 35) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 37
    if (cycle == 36) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b1;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 38
    if (cycle == 37) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b1;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 39
    if (cycle == 38) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b1;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 40
    if (cycle == 39) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 41
    if (cycle == 40) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b1;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b1;
    end

    // state 42
    if (cycle == 41) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 43
    if (cycle == 42) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 44
    if (cycle == 43) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 45
    if (cycle == 44) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b1;
    end

    // state 46
    if (cycle == 45) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 47
    if (cycle == 46) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 48
    if (cycle == 47) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b1;
    end

    // state 49
    if (cycle == 48) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 50
    if (cycle == 49) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 51
    if (cycle == 50) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 52
    if (cycle == 51) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 53
    if (cycle == 52) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 54
    if (cycle == 53) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 55
    if (cycle == 54) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 56
    if (cycle == 55) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 57
    if (cycle == 56) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 58
    if (cycle == 57) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b1;
    end

    // state 59
    if (cycle == 58) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 60
    if (cycle == 59) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 61
    if (cycle == 60) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 62
    if (cycle == 61) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 63
    if (cycle == 62) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 64
    if (cycle == 63) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 65
    if (cycle == 64) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b1;
    end

    // state 66
    if (cycle == 65) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 67
    if (cycle == 66) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b1;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b1;
    end

    // state 68
    if (cycle == 67) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b1;
    end

    // state 69
    if (cycle == 68) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 70
    if (cycle == 69) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 71
    if (cycle == 70) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 72
    if (cycle == 71) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 73
    if (cycle == 72) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 74
    if (cycle == 73) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 75
    if (cycle == 74) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 76
    if (cycle == 75) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 77
    if (cycle == 76) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b1;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b1;
    end

    // state 78
    if (cycle == 77) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 79
    if (cycle == 78) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 80
    if (cycle == 79) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b1;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 81
    if (cycle == 80) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b1;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b1;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b1;
    end

    // state 82
    if (cycle == 81) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b1;
    end

    // state 83
    if (cycle == 82) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    // state 84
    if (cycle == 83) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b1;
    end

    // state 85
    if (cycle == 84) begin
      PI_rst <= 1'b0;
      PI_spi_sclk <= 1'b0;
      PI_host_error <= 1'b0;
      PI_spi_mosi <= 1'b0;
      PI_host_rdata <= 16'b0000000000000000;
      PI_spi_cs_n <= 1'b0;
      PI_host_ready <= 1'b0;
    end

    genclock <= cycle < 85;
    cycle <= cycle + 1;
  end
endmodule
