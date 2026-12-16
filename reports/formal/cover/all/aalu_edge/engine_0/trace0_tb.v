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
  reg [1:0] PI_mode;
  reg [0:0] PI_rst;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_period_mode;
  reg [0:0] PI_read_stamp;
  reg [0:0] PI_pin;
  aalu_edge UUT (
    .mode(PI_mode),
    .rst(PI_rst),
    .clk(PI_clk),
    .period_mode(PI_period_mode),
    .read_stamp(PI_read_stamp),
    .pin(PI_pin)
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
    // UUT.$auto$async2sync.\cc:107:execute$234  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$232  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$238  = 1'b1;
    UUT.counter = 16'b0000000000000000;
    UUT.f_valid = 1'b0;
    UUT.flag = 1'b0;
    UUT.prev = 1'b0;
    UUT.stamp = 16'b0000000000000000;

    // state 0
    PI_mode = 2'b00;
    PI_rst = 1'b1;
    PI_period_mode = 1'b0;
    PI_read_stamp = 1'b0;
    PI_pin = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_mode <= 2'b01;
      PI_rst <= 1'b0;
      PI_period_mode <= 1'b0;
      PI_read_stamp <= 1'b0;
      PI_pin <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_mode <= 2'b11;
      PI_rst <= 1'b0;
      PI_period_mode <= 1'b0;
      PI_read_stamp <= 1'b1;
      PI_pin <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_mode <= 2'b00;
      PI_rst <= 1'b0;
      PI_period_mode <= 1'b0;
      PI_read_stamp <= 1'b0;
      PI_pin <= 1'b0;
    end

    genclock <= cycle < 3;
    cycle <= cycle + 1;
  end
endmodule
