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
  reg [4:0] PI_pin_in;
  reg [31:0] PI_engine_oe;
  reg [19:0] PI_win_base;
  reg [0:0] PI_io_enable;
  reg [7:0] PI_pin_io_in;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_rst;
  pinmap_mux_top UUT (
    .engine_out(PI_engine_out),
    .pin_in(PI_pin_in),
    .engine_oe(PI_engine_oe),
    .win_base(PI_win_base),
    .io_enable(PI_io_enable),
    .pin_io_in(PI_pin_io_in),
    .clk(PI_clk),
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
    // UUT.$auto$async2sync.\cc:107:execute$1181  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$851  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$1173  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1179  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1185  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1191  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$855  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$861  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$867  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$873  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$879  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$909  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$939  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$945  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$951  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$957  = 1'b1;
    UUT.u_mux.sync1 = 32'b00000000000000000000000000000000;
    UUT.u_mux.sync2 = 32'b00000000000000000000000000000000;
    UUT.f_pin = 5'b11111;

    // state 0
    PI_engine_out = 32'b00000000000000000001110010111110;
    PI_pin_in = 5'b11111;
    PI_engine_oe = 32'b00000000000000001101110011111110;
    PI_win_base = 20'b00100010101111000010;
    PI_io_enable = 1'b1;
    PI_pin_io_in = 8'b11111111;
    PI_rst = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_engine_out <= 32'b00000000000000000000000000000000;
      PI_pin_in <= 5'b00001;
      PI_engine_oe <= 32'b00000000000000000000000000000000;
      PI_win_base <= 20'b00000000000000000000;
      PI_io_enable <= 1'b0;
      PI_pin_io_in <= 8'b11111111;
      PI_rst <= 1'b0;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
