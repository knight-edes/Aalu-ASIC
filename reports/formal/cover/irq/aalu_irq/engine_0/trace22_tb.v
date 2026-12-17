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
  reg [15:0] PI_engine_clr;
  reg [7:0] PI_host_set;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_rst;
  reg [7:0] PI_host_clr;
  reg [15:0] PI_engine_set;
  aalu_irq UUT (
    .engine_clr(PI_engine_clr),
    .host_set(PI_host_set),
    .clk(PI_clk),
    .rst(PI_rst),
    .host_clr(PI_host_clr),
    .engine_set(PI_engine_set)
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
    // UUT.$auto$async2sync.\cc:107:execute$1329  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$1297  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1303  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1309  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1315  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1321  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1327  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1333  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1339  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1345  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1351  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1357  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1363  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1369  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1375  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1381  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1387  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1393  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1399  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1405  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1411  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1417  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1423  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1429  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1435  = 1'b1;
    UUT._witness_.anyinit_procdff_1047 = 1'b0;
    UUT._witness_.anyinit_procdff_1048 = 1'b0;
    UUT._witness_.anyinit_procdff_1049 = 1'b0;
    UUT._witness_.anyinit_procdff_1054 = 1'b0;
    UUT._witness_.anyinit_procdff_1055 = 1'b0;
    UUT._witness_.anyinit_procdff_1056 = 1'b0;
    UUT._witness_.anyinit_procdff_1061 = 1'b0;
    UUT._witness_.anyinit_procdff_1062 = 1'b0;
    UUT._witness_.anyinit_procdff_1063 = 1'b0;
    UUT._witness_.anyinit_procdff_1068 = 1'b0;
    UUT._witness_.anyinit_procdff_1069 = 1'b0;
    UUT._witness_.anyinit_procdff_1070 = 1'b0;
    UUT._witness_.anyinit_procdff_1075 = 1'b0;
    UUT._witness_.anyinit_procdff_1076 = 1'b0;
    UUT._witness_.anyinit_procdff_1077 = 1'b0;
    UUT._witness_.anyinit_procdff_1082 = 1'b0;
    UUT._witness_.anyinit_procdff_1083 = 1'b0;
    UUT._witness_.anyinit_procdff_1084 = 1'b0;
    UUT._witness_.anyinit_procdff_1089 = 1'b0;
    UUT._witness_.anyinit_procdff_1090 = 1'b0;
    UUT._witness_.anyinit_procdff_1091 = 1'b0;
    UUT._witness_.anyinit_procdff_1096 = 1'b0;
    UUT._witness_.anyinit_procdff_1097 = 1'b0;
    UUT._witness_.anyinit_procdff_1098 = 1'b0;
    UUT.f_valid = 1'b0;
    UUT.flags = 8'b11111111;

    // state 0
    PI_engine_clr = 16'b1000000000000000;
    PI_host_set = 8'b00000000;
    PI_rst = 1'b0;
    PI_host_clr = 8'b01111111;
    PI_engine_set = 16'b1111111000000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_engine_clr <= 16'b0000000000000000;
      PI_host_set <= 8'b00000000;
      PI_rst <= 1'b0;
      PI_host_clr <= 8'b00000000;
      PI_engine_set <= 16'b0000000000000000;
    end

    // state 2
    if (cycle == 1) begin
      PI_engine_clr <= 16'b0000000000000000;
      PI_host_set <= 8'b00000000;
      PI_rst <= 1'b0;
      PI_host_clr <= 8'b00000000;
      PI_engine_set <= 16'b0000000000000000;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
