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
  reg [7:0] PI_host_clr;
  reg [0:0] PI_rst;
  reg [31:0] PI_engine_set;
  wire [0:0] PI_clk = clock;
  reg [31:0] PI_engine_clr;
  reg [7:0] PI_host_set;
  aalu_irq UUT (
    .host_clr(PI_host_clr),
    .rst(PI_rst),
    .engine_set(PI_engine_set),
    .clk(PI_clk),
    .engine_clr(PI_engine_clr),
    .host_set(PI_host_set)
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
    // UUT.$auto$async2sync.\cc:107:execute$1086  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$1000  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1006  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1012  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1018  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1024  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1030  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1036  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1042  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1048  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1054  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1060  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1066  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1072  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1078  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1084  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1090  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1096  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1102  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1108  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$1114  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$976  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$982  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$988  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$994  = 1'b1;
    UUT._witness_.anyinit_procdff_726 = 1'b0;
    UUT._witness_.anyinit_procdff_727 = 1'b0;
    UUT._witness_.anyinit_procdff_728 = 1'b0;
    UUT._witness_.anyinit_procdff_733 = 1'b0;
    UUT._witness_.anyinit_procdff_734 = 1'b0;
    UUT._witness_.anyinit_procdff_735 = 1'b0;
    UUT._witness_.anyinit_procdff_740 = 1'b0;
    UUT._witness_.anyinit_procdff_741 = 1'b0;
    UUT._witness_.anyinit_procdff_742 = 1'b0;
    UUT._witness_.anyinit_procdff_747 = 1'b0;
    UUT._witness_.anyinit_procdff_748 = 1'b0;
    UUT._witness_.anyinit_procdff_749 = 1'b0;
    UUT._witness_.anyinit_procdff_754 = 1'b0;
    UUT._witness_.anyinit_procdff_755 = 1'b0;
    UUT._witness_.anyinit_procdff_756 = 1'b0;
    UUT._witness_.anyinit_procdff_761 = 1'b0;
    UUT._witness_.anyinit_procdff_762 = 1'b0;
    UUT._witness_.anyinit_procdff_763 = 1'b0;
    UUT._witness_.anyinit_procdff_768 = 1'b0;
    UUT._witness_.anyinit_procdff_769 = 1'b0;
    UUT._witness_.anyinit_procdff_770 = 1'b0;
    UUT._witness_.anyinit_procdff_775 = 1'b0;
    UUT._witness_.anyinit_procdff_776 = 1'b0;
    UUT._witness_.anyinit_procdff_777 = 1'b0;
    UUT.f_valid = 1'b0;
    UUT.flags = 8'b00000000;

    // state 0
    PI_host_clr = 8'b00000000;
    PI_rst = 1'b1;
    PI_engine_set = 32'b00000000000000000000000000000000;
    PI_engine_clr = 32'b00000000000000000000000000000000;
    PI_host_set = 8'b10000001;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_host_clr <= 8'b00000000;
      PI_rst <= 1'b0;
      PI_engine_set <= 32'b00000000000000000000000000000000;
      PI_engine_clr <= 32'b00000000000000000000000000000000;
      PI_host_set <= 8'b00000000;
    end

    // state 2
    if (cycle == 1) begin
      PI_host_clr <= 8'b00000000;
      PI_rst <= 1'b0;
      PI_engine_set <= 32'b00000000000000000000000000000000;
      PI_engine_clr <= 32'b00000000000000000000000000000000;
      PI_host_set <= 8'b00000000;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
