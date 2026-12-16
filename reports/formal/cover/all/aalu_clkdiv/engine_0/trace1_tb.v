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
  reg [7:0] PI_div_frac;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_div_restart;
  reg [0:0] PI_rst;
  reg [0:0] PI_en;
  reg [15:0] PI_div_int;
  reg [0:0] PI_restart;
  aalu_clkdiv UUT (
    .div_frac(PI_div_frac),
    .clk(PI_clk),
    .div_restart(PI_div_restart),
    .rst(PI_rst),
    .en(PI_en),
    .div_int(PI_div_int),
    .restart(PI_restart)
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
    // UUT.$auto$async2sync.\cc:107:execute$240  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$244  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$250  = 1'b1;
    UUT.acc = 8'b00000000;
    UUT.count = 17'b00000000000000000;
    UUT.f_valid = 1'b0;
    UUT.tick_ge = 1'b0;

    // state 0
    PI_div_frac = 8'b00000000;
    PI_div_restart = 1'b0;
    PI_rst = 1'b1;
    PI_en = 1'b0;
    PI_div_int = 16'b0000000000000000;
    PI_restart = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_div_frac <= 8'b00000001;
      PI_div_restart <= 1'b0;
      PI_rst <= 1'b0;
      PI_en <= 1'b1;
      PI_div_int <= 16'b0000000000000010;
      PI_restart <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_div_frac <= 8'b00000000;
      PI_div_restart <= 1'b0;
      PI_rst <= 1'b0;
      PI_en <= 1'b0;
      PI_div_int <= 16'b0000000000000000;
      PI_restart <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_div_frac <= 8'b00000000;
      PI_div_restart <= 1'b0;
      PI_rst <= 1'b0;
      PI_en <= 1'b0;
      PI_div_int <= 16'b0000000000000000;
      PI_restart <= 1'b0;
    end

    genclock <= cycle < 3;
    cycle <= cycle + 1;
  end
endmodule
