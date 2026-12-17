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
  reg [31:0] PI_gpio_in;
  wire [0:0] PI_clk = clock;
  reg [15:0] PI_engine_out;
  reg [15:0] PI_engine_oe;
  reg [0:0] PI_rst;
  reg [9:0] PI_win_base;
  aalu_pinmux UUT (
    .gpio_in(PI_gpio_in),
    .clk(PI_clk),
    .engine_out(PI_engine_out),
    .engine_oe(PI_engine_oe),
    .rst(PI_rst),
    .win_base(PI_win_base)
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
    // UUT.$auto$async2sync.\cc:107:execute$669  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$637  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$643  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$667  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$673  = 1'b1;
    UUT.sync1 = 32'b00000000000000000000000000000000;
    UUT.sync2 = 32'b00000000000000000000000000000000;
    UUT.f_pin = 5'b00000;

    // state 0
    PI_gpio_in = 32'b00000000000000000000000000000000;
    PI_engine_out = 16'b0000000000000000;
    PI_engine_oe = 16'b1111111111111110;
    PI_rst = 1'b0;
    PI_win_base = 10'b0000000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_gpio_in <= 32'b00000000000000000000000000000000;
      PI_engine_out <= 16'b0000000000000000;
      PI_engine_oe <= 16'b0000000000000000;
      PI_rst <= 1'b0;
      PI_win_base <= 10'b0000000000;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
