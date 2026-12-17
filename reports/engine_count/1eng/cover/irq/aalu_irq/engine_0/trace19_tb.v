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
  reg [7:0] PI_engine_set;
  reg [7:0] PI_host_set;
  reg [7:0] PI_host_clr;
  reg [0:0] PI_rst;
  wire [0:0] PI_clk = clock;
  reg [7:0] PI_engine_clr;
  aalu_irq UUT (
    .engine_set(PI_engine_set),
    .host_set(PI_host_set),
    .host_clr(PI_host_clr),
    .rst(PI_rst),
    .clk(PI_clk),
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
    // UUT.$auto$async2sync.\cc:107:execute$1327  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$1295  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1301  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1307  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1313  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1319  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1325  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1331  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1337  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1343  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1349  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1355  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1361  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1367  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1373  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1379  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1385  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1391  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1397  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1403  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1409  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1415  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1421  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1427  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1433  = 1'b1;
    UUT._witness_.anyinit_procdff_1045 = 1'b0;
    UUT._witness_.anyinit_procdff_1046 = 1'b0;
    UUT._witness_.anyinit_procdff_1047 = 1'b0;
    UUT._witness_.anyinit_procdff_1052 = 1'b0;
    UUT._witness_.anyinit_procdff_1053 = 1'b0;
    UUT._witness_.anyinit_procdff_1054 = 1'b0;
    UUT._witness_.anyinit_procdff_1059 = 1'b0;
    UUT._witness_.anyinit_procdff_1060 = 1'b0;
    UUT._witness_.anyinit_procdff_1061 = 1'b0;
    UUT._witness_.anyinit_procdff_1066 = 1'b0;
    UUT._witness_.anyinit_procdff_1067 = 1'b0;
    UUT._witness_.anyinit_procdff_1068 = 1'b0;
    UUT._witness_.anyinit_procdff_1073 = 1'b0;
    UUT._witness_.anyinit_procdff_1074 = 1'b0;
    UUT._witness_.anyinit_procdff_1075 = 1'b0;
    UUT._witness_.anyinit_procdff_1080 = 1'b0;
    UUT._witness_.anyinit_procdff_1081 = 1'b0;
    UUT._witness_.anyinit_procdff_1082 = 1'b0;
    UUT._witness_.anyinit_procdff_1087 = 1'b0;
    UUT._witness_.anyinit_procdff_1088 = 1'b0;
    UUT._witness_.anyinit_procdff_1089 = 1'b0;
    UUT._witness_.anyinit_procdff_1094 = 1'b0;
    UUT._witness_.anyinit_procdff_1095 = 1'b0;
    UUT._witness_.anyinit_procdff_1096 = 1'b0;
    UUT.f_valid = 1'b0;
    UUT.flags = 8'b11111111;

    // state 0
    PI_engine_set = 8'b01110000;
    PI_host_set = 8'b10000000;
    PI_host_clr = 8'b11111111;
    PI_rst = 1'b0;
    PI_engine_clr = 8'b00000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_engine_set <= 8'b00000000;
      PI_host_set <= 8'b00000000;
      PI_host_clr <= 8'b00000000;
      PI_rst <= 1'b0;
      PI_engine_clr <= 8'b00000000;
    end

    // state 2
    if (cycle == 1) begin
      PI_engine_set <= 8'b00000000;
      PI_host_set <= 8'b00000000;
      PI_host_clr <= 8'b00000000;
      PI_rst <= 1'b0;
      PI_engine_clr <= 8'b00000000;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
