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
  reg [31:0] PI_engine_out;
  reg [31:0] PI_engine_oe;
  reg [31:0] PI_gpio_in;
  wire [0:0] PI_clk = clock;
  reg [19:0] PI_win_base;
  reg [0:0] PI_rst;
  aalu_pinmux UUT (
    .engine_out(PI_engine_out),
    .engine_oe(PI_engine_oe),
    .gpio_in(PI_gpio_in),
    .clk(PI_clk),
    .win_base(PI_win_base),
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
    // UUT.$auto$async2sync.\cc:107:execute$728  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$726  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$732  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$738  = 1'b1;
    UUT.sync1 = 32'b00000000000000000000000000000000;
    UUT.sync2 = 32'b00000000000000000000000000000000;
    UUT.f_pin = 5'b00000;

    // state 0
    PI_engine_out = 32'b00000000000000000000000000000000;
    PI_engine_oe = 32'b10000001111111111111111000000011;
    PI_gpio_in = 32'b00000000000000000000000000000000;
    PI_win_base = 20'b11001101110111111111;
    PI_rst = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_engine_out <= 32'b00000000000000000000000000000000;
      PI_engine_oe <= 32'b00000000000000000000000000000000;
      PI_gpio_in <= 32'b00000000000000000000000000000000;
      PI_win_base <= 20'b00000000000000000000;
      PI_rst <= 1'b0;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
