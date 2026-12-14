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
  reg [0:0] PI_flush;
  reg [15:0] PI_wdata;
  reg [0:0] PI_pop;
  reg [0:0] PI_rst;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_push;
  aalu_fifo UUT (
    .flush(PI_flush),
    .wdata(PI_wdata),
    .pop(PI_pop),
    .rst(PI_rst),
    .clk(PI_clk),
    .push(PI_push)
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
    // UUT.$auto$async2sync.\cc:107:execute$425  = 1'b1;
    // UUT.$auto$async2sync.\cc:107:execute$431  = 1'b1;
    // UUT.$auto$async2sync.\cc:107:execute$437  = 1'b1;
    // UUT.$auto$async2sync.\cc:107:execute$443  = 1'b1;
    // UUT.$auto$async2sync.\cc:107:execute$449  = 1'b1;
    // UUT.$auto$async2sync.\cc:107:execute$455  = 1'b1;
    // UUT.$auto$async2sync.\cc:107:execute$461  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$423  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$429  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$435  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$441  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$447  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$453  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$459  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$465  = 1'b1;
    // UUT.$past$aalu_fifo.\v:45$4$0  = 1'b0;
    UUT._witness_.anyinit_procdff_372 = 1'b1;
    UUT._witness_.anyinit_procdff_373 = 1'b1;
    UUT._witness_.anyinit_procdff_374 = 3'b000;
    UUT._witness_.anyinit_procdff_375 = 3'b000;
    UUT._witness_.anyinit_procdff_376 = 3'b011;
    UUT.f_valid = 1'b1;
    UUT.level = 3'b011;
    UUT.rd = 2'b11;
    UUT.wr = 2'b00;
    UUT.f_queue[2'b00] = 16'b1111111110100111;
    UUT.f_queue[2'b01] = 16'b0100010000000100;
    UUT.f_queue[2'b10] = 16'b0111111100100111;
    UUT.f_queue[2'b11] = 16'b1111110000100100;
    UUT.mem[2'b11] = 16'b1111111110100111;
    UUT.mem[2'b00] = 16'b0100010000000100;
    UUT.mem[2'b01] = 16'b0111111100100111;
    UUT.mem[2'b10] = 16'b0100010000000100;

    // state 0
    PI_flush = 1'b0;
    PI_wdata = 16'b0100010000000100;
    PI_pop = 1'b0;
    PI_rst = 1'b0;
    PI_push = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b1111111111111010;
      PI_pop <= 1'b0;
      PI_rst <= 1'b0;
      PI_push <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b1111111111111011;
      PI_pop <= 1'b0;
      PI_rst <= 1'b0;
      PI_push <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b0;
      PI_rst <= 1'b0;
      PI_push <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b1111111111111111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 5
    if (cycle == 4) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b1111111111111111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0111111100100111;
      PI_pop <= 1'b0;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 7
    if (cycle == 6) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b0;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 8
    if (cycle == 7) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b1111111101111111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b0;
    end

    // state 9
    if (cycle == 8) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b1111111111111111;
      PI_pop <= 1'b0;
      PI_rst <= 1'b0;
      PI_push <= 1'b0;
    end

    // state 10
    if (cycle == 9) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0111111100100111;
      PI_pop <= 1'b0;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 11
    if (cycle == 10) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b1111111111111111;
      PI_pop <= 1'b0;
      PI_rst <= 1'b0;
      PI_push <= 1'b0;
    end

    // state 12
    if (cycle == 11) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b0;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 13
    if (cycle == 12) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0111111100100111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 14
    if (cycle == 13) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 15
    if (cycle == 14) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0111111100100111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 16
    if (cycle == 15) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b0;
    end

    // state 17
    if (cycle == 16) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 18
    if (cycle == 17) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0111111100100111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 19
    if (cycle == 18) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 20
    if (cycle == 19) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 21
    if (cycle == 20) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b0;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 22
    if (cycle == 21) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 23
    if (cycle == 22) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 24
    if (cycle == 23) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 25
    if (cycle == 24) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 26
    if (cycle == 25) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 27
    if (cycle == 26) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 28
    if (cycle == 27) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 29
    if (cycle == 28) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 30
    if (cycle == 29) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 31
    if (cycle == 30) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 32
    if (cycle == 31) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 33
    if (cycle == 32) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 34
    if (cycle == 33) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 35
    if (cycle == 34) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 36
    if (cycle == 35) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b1111111111111111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b0;
    end

    // state 37
    if (cycle == 36) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b0;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 38
    if (cycle == 37) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 39
    if (cycle == 38) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 40
    if (cycle == 39) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 41
    if (cycle == 40) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 42
    if (cycle == 41) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 43
    if (cycle == 42) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 44
    if (cycle == 43) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000100;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 45
    if (cycle == 44) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100010000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 46
    if (cycle == 45) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0100000000000111;
      PI_pop <= 1'b1;
      PI_rst <= 1'b0;
      PI_push <= 1'b1;
    end

    // state 47
    if (cycle == 46) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0000000000000000;
      PI_pop <= 1'b0;
      PI_rst <= 1'b1;
      PI_push <= 1'b0;
    end

    // state 48
    if (cycle == 47) begin
      PI_flush <= 1'b0;
      PI_wdata <= 16'b0000000000000000;
      PI_pop <= 1'b0;
      PI_rst <= 1'b1;
      PI_push <= 1'b0;
    end

    genclock <= cycle < 48;
    cycle <= cycle + 1;
  end
endmodule
