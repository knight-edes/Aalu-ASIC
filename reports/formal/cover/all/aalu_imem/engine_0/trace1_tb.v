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
  reg [23:0] PI_fetch_addr;
  reg [0:0] PI_wr_en;
  reg [15:0] PI_wr_data;
  wire [0:0] PI_clk = clock;
  reg [5:0] PI_wr_addr;
  aalu_imem UUT (
    .fetch_addr(PI_fetch_addr),
    .wr_en(PI_wr_en),
    .wr_data(PI_wr_data),
    .clk(PI_clk),
    .wr_addr(PI_wr_addr)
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
    // UUT.$auto$async2sync.\cc:107:execute$167  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$153  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$159  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$165  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$171  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$225  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$231  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$237  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$243  = 1'b1;
    UUT.f_written = 1'b0;
    UUT.f_addr = 6'b111110;
    UUT.mem[6'b111110] = 16'b0000000000000000;
    UUT.mem[6'b000000] = 16'b0000000000000000;
    UUT.mem[6'b111111] = 16'b0000000000000000;

    // state 0
    PI_fetch_addr = 24'b000000000000000000000000;
    PI_wr_en = 1'b1;
    PI_wr_data = 16'b0000000000000000;
    PI_wr_addr = 6'b111110;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_fetch_addr <= 24'b111110111110111111111111;
      PI_wr_en <= 1'b1;
      PI_wr_data <= 16'b0000000000000000;
      PI_wr_addr <= 6'b111110;
    end

    // state 2
    if (cycle == 1) begin
      PI_fetch_addr <= 24'b000000000000000000000000;
      PI_wr_en <= 1'b0;
      PI_wr_data <= 16'b0000000000000000;
      PI_wr_addr <= 6'b000000;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
