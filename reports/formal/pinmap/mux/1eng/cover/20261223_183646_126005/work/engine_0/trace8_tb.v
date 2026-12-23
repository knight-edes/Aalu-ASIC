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
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_io_enable;
  reg [7:0] PI_engine_oe;
  reg [7:0] PI_pin_io_in;
  reg [7:0] PI_engine_out;
  reg [4:0] PI_pin_in;
  reg [4:0] PI_win_base;
  reg [0:0] PI_rst;
  pinmap_mux_top UUT (
    .clk(PI_clk),
    .io_enable(PI_io_enable),
    .engine_oe(PI_engine_oe),
    .pin_io_in(PI_pin_io_in),
    .engine_out(PI_engine_out),
    .pin_in(PI_pin_in),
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
    // UUT.$auto$async2sync.\cc:107:execute$583  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$715  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$569  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$575  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$581  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$587  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$593  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$623  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$635  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$707  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$713  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$719  = 1'b1;
    UUT.u_mux.sync1 = 32'b00000000000000000000000000000000;
    UUT.u_mux.sync2 = 32'b00000000000000000000000000000000;
    UUT.f_pin = 5'b01000;

    // state 0
    PI_io_enable = 1'b1;
    PI_engine_oe = 8'b11111111;
    PI_pin_io_in = 8'b11111111;
    PI_engine_out = 8'b00000010;
    PI_pin_in = 5'b11111;
    PI_win_base = 5'b01000;
    PI_rst = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_io_enable <= 1'b0;
      PI_engine_oe <= 8'b00000000;
      PI_pin_io_in <= 8'b11111111;
      PI_engine_out <= 8'b00000000;
      PI_pin_in <= 5'b00001;
      PI_win_base <= 5'b00000;
      PI_rst <= 1'b0;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
