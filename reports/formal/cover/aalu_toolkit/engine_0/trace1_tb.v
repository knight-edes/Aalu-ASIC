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
  reg [0:0] PI_encode_bit;
  reg [0:0] PI_line_en_n;
  reg [0:0] PI_data_bit;
  reg [0:0] PI_crc_en_n;
  reg [15:0] PI_crc_init;
  reg [1:0] PI_line_mode;
  reg [0:0] PI_stuff_mode;
  reg [0:0] PI_last_n;
  reg [15:0] PI_crc_n;
  reg [0:0] PI_stuff_pol;
  reg [3:0] PI_crc_len_m1;
  reg [0:0] PI_raw_bit;
  reg [0:0] PI_rst;
  reg [0:0] PI_line_n;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_crc_align;
  reg [2:0] PI_stuff_limit;
  reg [3:0] PI_run_n;
  reg [0:0] PI_stuff_en_n;
  reg [0:0] PI_err_n;
  reg [15:0] PI_crc_poly;
  aalu_toolkit UUT (
    .encode_bit(PI_encode_bit),
    .line_en_n(PI_line_en_n),
    .data_bit(PI_data_bit),
    .crc_en_n(PI_crc_en_n),
    .crc_init(PI_crc_init),
    .line_mode(PI_line_mode),
    .stuff_mode(PI_stuff_mode),
    .last_n(PI_last_n),
    .crc_n(PI_crc_n),
    .stuff_pol(PI_stuff_pol),
    .crc_len_m1(PI_crc_len_m1),
    .raw_bit(PI_raw_bit),
    .rst(PI_rst),
    .line_n(PI_line_n),
    .clk(PI_clk),
    .crc_align(PI_crc_align),
    .stuff_limit(PI_stuff_limit),
    .run_n(PI_run_n),
    .stuff_en_n(PI_stuff_en_n),
    .err_n(PI_err_n),
    .crc_poly(PI_crc_poly)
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
    // UUT.$auto$async2sync.\cc:107:execute$359  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$363  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$369  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$375  = 1'b1;
    UUT.crc = 16'b0000000000000000;
    UUT.crc_en = 1'b0;
    UUT.f_valid = 1'b0;
    UUT.last_bit = 1'b0;
    UUT.line_en = 1'b0;
    UUT.line_st = 1'b0;
    UUT.run = 4'b0000;
    UUT.stuff_en = 1'b0;
    UUT.stuff_err = 1'b0;

    // state 0
    PI_encode_bit = 1'b0;
    PI_line_en_n = 1'b0;
    PI_data_bit = 1'b0;
    PI_crc_en_n = 1'b0;
    PI_crc_init = 16'b0000000000000000;
    PI_line_mode = 2'b00;
    PI_stuff_mode = 1'b0;
    PI_last_n = 1'b0;
    PI_crc_n = 16'b0000000000000000;
    PI_stuff_pol = 1'b0;
    PI_crc_len_m1 = 4'b0000;
    PI_raw_bit = 1'b0;
    PI_rst = 1'b1;
    PI_line_n = 1'b0;
    PI_crc_align = 1'b0;
    PI_stuff_limit = 3'b000;
    PI_run_n = 4'b0000;
    PI_stuff_en_n = 1'b0;
    PI_err_n = 1'b0;
    PI_crc_poly = 16'b0000000000000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_encode_bit <= 1'b0;
      PI_line_en_n <= 1'b1;
      PI_data_bit <= 1'b0;
      PI_crc_en_n <= 1'b0;
      PI_crc_init <= 16'b0000000000000000;
      PI_line_mode <= 2'b00;
      PI_stuff_mode <= 1'b0;
      PI_last_n <= 1'b0;
      PI_crc_n <= 16'b0000000000000000;
      PI_stuff_pol <= 1'b0;
      PI_crc_len_m1 <= 4'b0000;
      PI_raw_bit <= 1'b0;
      PI_rst <= 1'b0;
      PI_line_n <= 1'b0;
      PI_crc_align <= 1'b0;
      PI_stuff_limit <= 3'b000;
      PI_run_n <= 4'b0111;
      PI_stuff_en_n <= 1'b1;
      PI_err_n <= 1'b0;
      PI_crc_poly <= 16'b0000000000000000;
    end

    // state 2
    if (cycle == 1) begin
      PI_encode_bit <= 1'b0;
      PI_line_en_n <= 1'b0;
      PI_data_bit <= 1'b0;
      PI_crc_en_n <= 1'b0;
      PI_crc_init <= 16'b0000000000000000;
      PI_line_mode <= 2'b10;
      PI_stuff_mode <= 1'b0;
      PI_last_n <= 1'b0;
      PI_crc_n <= 16'b0000000000000000;
      PI_stuff_pol <= 1'b0;
      PI_crc_len_m1 <= 4'b0000;
      PI_raw_bit <= 1'b0;
      PI_rst <= 1'b0;
      PI_line_n <= 1'b0;
      PI_crc_align <= 1'b0;
      PI_stuff_limit <= 3'b111;
      PI_run_n <= 4'b0000;
      PI_stuff_en_n <= 1'b0;
      PI_err_n <= 1'b0;
      PI_crc_poly <= 16'b0000000000000000;
    end

    // state 3
    if (cycle == 2) begin
      PI_encode_bit <= 1'b0;
      PI_line_en_n <= 1'b0;
      PI_data_bit <= 1'b0;
      PI_crc_en_n <= 1'b0;
      PI_crc_init <= 16'b0000000000000000;
      PI_line_mode <= 2'b00;
      PI_stuff_mode <= 1'b0;
      PI_last_n <= 1'b0;
      PI_crc_n <= 16'b0000000000000000;
      PI_stuff_pol <= 1'b0;
      PI_crc_len_m1 <= 4'b0000;
      PI_raw_bit <= 1'b0;
      PI_rst <= 1'b0;
      PI_line_n <= 1'b0;
      PI_crc_align <= 1'b0;
      PI_stuff_limit <= 3'b000;
      PI_run_n <= 4'b0000;
      PI_stuff_en_n <= 1'b0;
      PI_err_n <= 1'b0;
      PI_crc_poly <= 16'b0000000000000000;
    end

    genclock <= cycle < 3;
    cycle <= cycle + 1;
  end
endmodule
