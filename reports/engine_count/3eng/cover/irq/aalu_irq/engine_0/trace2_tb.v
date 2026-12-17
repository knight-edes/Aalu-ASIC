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
  reg [7:0] PI_host_set;
  reg [23:0] PI_engine_set;
  wire [0:0] PI_clk = clock;
  reg [7:0] PI_host_clr;
  reg [0:0] PI_rst;
  reg [23:0] PI_engine_clr;
  aalu_irq UUT (
    .host_set(PI_host_set),
    .engine_set(PI_engine_set),
    .clk(PI_clk),
    .host_clr(PI_host_clr),
    .rst(PI_rst),
    .engine_clr(PI_engine_clr)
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
    // UUT.$auto$async2sync.\cc:107:execute$1331  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$1299  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1305  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1311  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1317  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1323  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1329  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1335  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1341  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1347  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1353  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1359  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1365  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1371  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1377  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1383  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1389  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1395  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1401  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1407  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1413  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1419  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1425  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1431  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1437  = 1'b1;
    UUT._witness_.anyinit_procdff_1049 = 1'b0;
    UUT._witness_.anyinit_procdff_1050 = 1'b0;
    UUT._witness_.anyinit_procdff_1051 = 1'b0;
    UUT._witness_.anyinit_procdff_1056 = 1'b0;
    UUT._witness_.anyinit_procdff_1057 = 1'b0;
    UUT._witness_.anyinit_procdff_1058 = 1'b0;
    UUT._witness_.anyinit_procdff_1063 = 1'b0;
    UUT._witness_.anyinit_procdff_1064 = 1'b0;
    UUT._witness_.anyinit_procdff_1065 = 1'b0;
    UUT._witness_.anyinit_procdff_1070 = 1'b0;
    UUT._witness_.anyinit_procdff_1071 = 1'b0;
    UUT._witness_.anyinit_procdff_1072 = 1'b0;
    UUT._witness_.anyinit_procdff_1077 = 1'b0;
    UUT._witness_.anyinit_procdff_1078 = 1'b0;
    UUT._witness_.anyinit_procdff_1079 = 1'b0;
    UUT._witness_.anyinit_procdff_1084 = 1'b0;
    UUT._witness_.anyinit_procdff_1085 = 1'b0;
    UUT._witness_.anyinit_procdff_1086 = 1'b0;
    UUT._witness_.anyinit_procdff_1091 = 1'b0;
    UUT._witness_.anyinit_procdff_1092 = 1'b0;
    UUT._witness_.anyinit_procdff_1093 = 1'b0;
    UUT._witness_.anyinit_procdff_1098 = 1'b0;
    UUT._witness_.anyinit_procdff_1099 = 1'b0;
    UUT._witness_.anyinit_procdff_1100 = 1'b0;
    UUT.f_valid = 1'b0;
    UUT.flags = 8'b00000000;

    // state 0
    PI_host_set = 8'b00000000;
    PI_engine_set = 24'b111000000000000000000000;
    PI_host_clr = 8'b00000000;
    PI_rst = 1'b1;
    PI_engine_clr = 24'b000000000000000000000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_host_set <= 8'b00000000;
      PI_engine_set <= 24'b000000000000000000000000;
      PI_host_clr <= 8'b00000000;
      PI_rst <= 1'b0;
      PI_engine_clr <= 24'b000000000000000000000000;
    end

    // state 2
    if (cycle == 1) begin
      PI_host_set <= 8'b00000000;
      PI_engine_set <= 24'b000000000000000000000000;
      PI_host_clr <= 8'b00000000;
      PI_rst <= 1'b0;
      PI_engine_clr <= 24'b000000000000000000000000;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
