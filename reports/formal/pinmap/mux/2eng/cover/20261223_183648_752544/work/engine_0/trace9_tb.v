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
  reg [9:0] PI_win_base;
  reg [0:0] PI_io_enable;
  reg [4:0] PI_pin_in;
  reg [7:0] PI_pin_io_in;
  reg [15:0] PI_engine_out;
  reg [0:0] PI_rst;
  wire [0:0] PI_clk = clock;
  reg [15:0] PI_engine_oe;
  pinmap_mux_top UUT (
    .win_base(PI_win_base),
    .io_enable(PI_io_enable),
    .pin_in(PI_pin_in),
    .pin_io_in(PI_pin_io_in),
    .engine_out(PI_engine_out),
    .rst(PI_rst),
    .clk(PI_clk),
    .engine_oe(PI_engine_oe)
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
    // UUT.$auto$async2sync.\cc:107:execute$747  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$673  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$679  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$685  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$691  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$697  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$727  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$745  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$751  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$871  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$877  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$883  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$889  = 1'b1;
    UUT.u_mux.sync1 = 32'b00000000000000000000000000000000;
    UUT.u_mux.sync2 = 32'b00000000000000000000000000000000;
    UUT.f_pin = 5'b01010;

    // state 0
    PI_win_base = 10'b0001000000;
    PI_io_enable = 1'b1;
    PI_pin_in = 5'b11111;
    PI_pin_io_in = 8'b11111111;
    PI_engine_out = 16'b1011111000000100;
    PI_rst = 1'b0;
    PI_engine_oe = 16'b1111111100000100;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_win_base <= 10'b0000000000;
      PI_io_enable <= 1'b0;
      PI_pin_in <= 5'b00001;
      PI_pin_io_in <= 8'b11111111;
      PI_engine_out <= 16'b0000000000000000;
      PI_rst <= 1'b0;
      PI_engine_oe <= 16'b0000000000000000;
    end

    genclock <= cycle < 1;
    cycle <= cycle + 1;
  end
endmodule
