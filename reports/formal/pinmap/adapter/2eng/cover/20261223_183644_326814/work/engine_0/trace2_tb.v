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
  reg [4:0] PI_pin_in;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_io_enable;
  reg [31:0] PI_gpio_oe;
  reg [7:0] PI_pin_io_in;
  pinmap_adapter_formal UUT (
    .gpio_out(PI_gpio_out),
    .pin_in(PI_pin_in),
    .clk(PI_clk),
    .io_enable(PI_io_enable),
    .gpio_oe(PI_gpio_oe),
    .pin_io_in(PI_pin_io_in)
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
    // UUT.$auto$async2sync.\cc:107:execute$89  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$105  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$111  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$117  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$93  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$99  = 1'b1;

    // state 0
    PI_gpio_out = 32'b11111111111111111111110100000000;
    PI_pin_in = 5'b11111;
    PI_io_enable = 1'b1;
    PI_gpio_oe = 32'b11111111111111111111110111111111;
    PI_pin_io_in = 8'b11111111;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_gpio_out <= 32'b00000000000000000000000000000000;
      PI_pin_in <= 5'b00001;
      PI_io_enable <= 1'b0;
      PI_gpio_oe <= 32'b00000000000000000000000000000000;
      PI_pin_io_in <= 8'b11111111;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
