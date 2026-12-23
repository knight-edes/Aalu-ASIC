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
  reg [0:0] PI_io_enable;
  reg [23:0] PI_engine_oe;
  reg [4:0] PI_pin_in;
  wire [0:0] PI_clk = clock;
  reg [7:0] PI_pin_io_in;
  reg [23:0] PI_engine_out;
  reg [14:0] PI_win_base;
  pinmap_mux_top UUT (
    .rst(PI_rst),
    .io_enable(PI_io_enable),
    .engine_oe(PI_engine_oe),
    .pin_in(PI_pin_in),
    .clk(PI_clk),
    .pin_io_in(PI_pin_io_in),
    .engine_out(PI_engine_out),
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
    // UUT.$auto$async2sync.\cc:107:execute$1036  = 1'b0;
    // UUT.$auto$async2sync.\cc:107:execute$760  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$1022  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1028  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1034  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1040  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$764  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$770  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$776  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$782  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$788  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$818  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$842  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$848  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$854  = 1'b1;
    UUT.u_mux.sync1 = 32'b00000000000000000000000000000000;
    UUT.u_mux.sync2 = 32'b00000000000000000000000000000000;
    UUT.f_pin = 5'b11111;

    // state 0
    PI_rst = 1'b0;
    PI_io_enable = 1'b1;
    PI_engine_oe = 24'b000001011100011101111001;
    PI_pin_in = 5'b11111;
    PI_pin_io_in = 8'b11111111;
    PI_engine_out = 24'b000000000000000000000000;
    PI_win_base = 15'b000000100100000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_rst <= 1'b0;
      PI_io_enable <= 1'b0;
      PI_engine_oe <= 24'b000000000000000000000000;
      PI_pin_in <= 5'b00001;
      PI_pin_io_in <= 8'b11111111;
      PI_engine_out <= 24'b000000000000000000000000;
      PI_win_base <= 15'b000000000000000;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
