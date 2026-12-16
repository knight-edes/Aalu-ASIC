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
  reg [0:0] PI_push;
  reg [15:0] PI_wdata;
  reg [0:0] PI_flush;
  reg [0:0] PI_rst;
  reg [0:0] PI_pop;
  wire [0:0] PI_clk = clock;
  aalu_fifo UUT (
    .push(PI_push),
    .wdata(PI_wdata),
    .flush(PI_flush),
    .rst(PI_rst),
    .pop(PI_pop),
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
    // UUT.$auto$async2sync.\cc:107:execute$479  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$471  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$477  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$483  = 1'b1;
    UUT._witness_.anyinit_procdff_377 = 1'b0;
    UUT.f_valid = 1'b0;
    UUT.level = 3'b100;
    UUT.rd = 2'b00;
    UUT.wr = 2'b00;
    UUT.mem[2'b00] = 16'b0000000000000000;

    // state 0
    PI_push = 1'b0;
    PI_wdata = 16'b0000000000000000;
    PI_flush = 1'b0;
    PI_rst = 1'b1;
    PI_pop = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_push <= 1'b1;
      PI_wdata <= 16'b0000000000000000;
      PI_flush <= 1'b0;
      PI_rst <= 1'b0;
      PI_pop <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_push <= 1'b1;
      PI_wdata <= 16'b0000000000000000;
      PI_flush <= 1'b0;
      PI_rst <= 1'b0;
      PI_pop <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_push <= 1'b1;
      PI_wdata <= 16'b0000000000000000;
      PI_flush <= 1'b0;
      PI_rst <= 1'b0;
      PI_pop <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      PI_push <= 1'b1;
      PI_wdata <= 16'b0000000000000000;
      PI_flush <= 1'b0;
      PI_rst <= 1'b0;
      PI_pop <= 1'b0;
    end

    // state 5
    if (cycle == 4) begin
      PI_push <= 1'b1;
      PI_wdata <= 16'b0000000000000000;
      PI_flush <= 1'b1;
      PI_rst <= 1'b1;
      PI_pop <= 1'b1;
    end

    // state 6
    if (cycle == 5) begin
      PI_push <= 1'b0;
      PI_wdata <= 16'b0000000000000000;
      PI_flush <= 1'b0;
      PI_rst <= 1'b0;
      PI_pop <= 1'b0;
    end

    genclock <= cycle < 6;
    cycle <= cycle + 1;
  end
endmodule
