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
  reg [17:0] PI_fetch_addr;
  reg [15:0] PI_wr_data;
  wire [0:0] PI_clk = clock;
  reg [5:0] PI_wr_addr;
  reg [0:0] PI_wr_en;
  aalu_imem UUT (
    .fetch_addr(PI_fetch_addr),
    .wr_data(PI_wr_data),
    .clk(PI_clk),
    .wr_addr(PI_wr_addr),
    .wr_en(PI_wr_en)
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
    // UUT.$auto$async2sync.\cc:107:execute$180  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$178  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$184  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$190  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$196  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$238  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$244  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$250  = 1'b1;
    UUT.f_written = 1'b0;
    UUT.f_addr = 6'b011111;
    UUT.mem[6'b011111] = 16'b0000000000000000;
    UUT.mem[6'b000000] = 16'b0000000000000000;
    UUT.mem[6'b011110] = 16'b0000000000000000;

    // state 0
    PI_fetch_addr = 18'b000000000000000000;
    PI_wr_data = 16'b0000000000000000;
    PI_wr_addr = 6'b011111;
    PI_wr_en = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_fetch_addr <= 18'b011110011111011111;
      PI_wr_data <= 16'b0000000000000000;
      PI_wr_addr <= 6'b011111;
      PI_wr_en <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_fetch_addr <= 18'b000000000000000000;
      PI_wr_data <= 16'b0000000000000000;
      PI_wr_addr <= 6'b000000;
      PI_wr_en <= 1'b0;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
