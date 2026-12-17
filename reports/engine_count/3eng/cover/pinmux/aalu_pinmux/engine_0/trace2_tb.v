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
  reg [14:0] PI_win_base;
  reg [0:0] PI_rst;
  reg [23:0] PI_engine_oe;
  reg [23:0] PI_engine_out;
  reg [31:0] PI_gpio_in;
  wire [0:0] PI_clk = clock;
  aalu_pinmux UUT (
    .win_base(PI_win_base),
    .rst(PI_rst),
    .engine_oe(PI_engine_oe),
    .engine_out(PI_engine_out),
    .gpio_in(PI_gpio_in),
    .clk(PI_clk)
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
    // UUT.$auto$async2sync.\cc:107:execute$790  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$782  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$788  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$794  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$818  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$824  = 1'b1;
    UUT.sync1 = 32'b00000000000000000000000000000000;
    UUT.sync2 = 32'b00000000000000000000000000000000;
    UUT.f_pin = 5'b01010;

    // state 0
    PI_win_base = 15'b000110101011111;
    PI_rst = 1'b0;
    PI_engine_oe = 24'b101111111101000111101110;
    PI_engine_out = 24'b000000000000000000000000;
    PI_gpio_in = 32'b00000000000000000000000000000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_win_base <= 15'b000000000000000;
      PI_rst <= 1'b0;
      PI_engine_oe <= 24'b000000000000000000000000;
      PI_engine_out <= 24'b000000000000000000000000;
      PI_gpio_in <= 32'b00000000000000000000000000000000;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
