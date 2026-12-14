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
  reg [4:0] PI_wrap_top;
  reg [0:0] PI_in_shiftdir;
  reg [0:0] PI_crc_align;
  reg [0:0] PI_status_sel;
  reg [2:0] PI_stuff_limit;
  reg [7:0] PI_clkdiv_frac;
  reg [31:0] PI_gpio_in;
  reg [2:0] PI_sideset_count;
  reg [15:0] PI_imem_rdata;
  reg [0:0] PI_rx_pop;
  reg [15:0] PI_match_val;
  wire [0:0] PI_clk = clock;
  reg [5:0] PI_progbase;
  reg [15:0] PI_crc_poly;
  reg [0:0] PI_rst;
  reg [0:0] PI_side_pindir;
  reg [15:0] PI_clkdiv_int;
  reg [1:0] PI_edge_mode;
  reg [0:0] PI_en;
  reg [0:0] PI_force_valid;
  reg [7:0] PI_irq_flags;
  reg [3:0] PI_out_count;
  reg [0:0] PI_tx_push;
  reg [3:0] PI_crc_len_m1;
  reg [0:0] PI_flush;
  reg [0:0] PI_stuff_mode;
  reg [0:0] PI_out_shiftdir;
  reg [0:0] PI_side_en;
  reg [2:0] PI_edge_pin;
  reg [0:0] PI_autopush;
  reg [2:0] PI_jmp_pin;
  reg [0:0] PI_autopull;
  reg [2:0] PI_out_base;
  reg [15:0] PI_tx_wdata;
  reg [2:0] PI_jmp_sel;
  reg [2:0] PI_set_base;
  reg [4:0] PI_wrap_bottom;
  reg [2:0] PI_in_base;
  reg [2:0] PI_set_count;
  reg [2:0] PI_status_n;
  reg [1:0] PI_line_mode;
  reg [2:0] PI_sideset_base;
  reg [7:0] PI_win_in;
  reg [15:0] PI_force_instr;
  reg [3:0] PI_pull_thresh;
  reg [0:0] PI_div_restart;
  reg [0:0] PI_edge_period;
  reg [3:0] PI_push_thresh;
  reg [15:0] PI_match_mask;
  reg [0:0] PI_stuff_pol;
  reg [0:0] PI_restart;
  reg [15:0] PI_crc_init;
  aalu_engine UUT (
    .wrap_top(PI_wrap_top),
    .in_shiftdir(PI_in_shiftdir),
    .crc_align(PI_crc_align),
    .status_sel(PI_status_sel),
    .stuff_limit(PI_stuff_limit),
    .clkdiv_frac(PI_clkdiv_frac),
    .gpio_in(PI_gpio_in),
    .sideset_count(PI_sideset_count),
    .imem_rdata(PI_imem_rdata),
    .rx_pop(PI_rx_pop),
    .match_val(PI_match_val),
    .clk(PI_clk),
    .progbase(PI_progbase),
    .crc_poly(PI_crc_poly),
    .rst(PI_rst),
    .side_pindir(PI_side_pindir),
    .clkdiv_int(PI_clkdiv_int),
    .edge_mode(PI_edge_mode),
    .en(PI_en),
    .force_valid(PI_force_valid),
    .irq_flags(PI_irq_flags),
    .out_count(PI_out_count),
    .tx_push(PI_tx_push),
    .crc_len_m1(PI_crc_len_m1),
    .flush(PI_flush),
    .stuff_mode(PI_stuff_mode),
    .out_shiftdir(PI_out_shiftdir),
    .side_en(PI_side_en),
    .edge_pin(PI_edge_pin),
    .autopush(PI_autopush),
    .jmp_pin(PI_jmp_pin),
    .autopull(PI_autopull),
    .out_base(PI_out_base),
    .tx_wdata(PI_tx_wdata),
    .jmp_sel(PI_jmp_sel),
    .set_base(PI_set_base),
    .wrap_bottom(PI_wrap_bottom),
    .in_base(PI_in_base),
    .set_count(PI_set_count),
    .status_n(PI_status_n),
    .line_mode(PI_line_mode),
    .sideset_base(PI_sideset_base),
    .win_in(PI_win_in),
    .force_instr(PI_force_instr),
    .pull_thresh(PI_pull_thresh),
    .div_restart(PI_div_restart),
    .edge_period(PI_edge_period),
    .push_thresh(PI_push_thresh),
    .match_mask(PI_match_mask),
    .stuff_pol(PI_stuff_pol),
    .restart(PI_restart),
    .crc_init(PI_crc_init)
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
    // UUT.$auto$async2sync.\cc:107:execute$12347  = 1'b0;
    // UUT.$auto$async2sync.\cc:116:execute$12327  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$12333  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$12339  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$12345  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$12351  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$12357  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$12363  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$12369  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$12375  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$12381  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$12387  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$12393  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$12399  = 1'b1;
    // UUT.$auto$async2sync.\cc:116:execute$12405  = 1'b1;
    UUT.delay_cnt = 5'b00000;
    // UUT.divider.$auto$async2sync.\cc:107:execute$12179  = 1'b0;
    // UUT.divider.$auto$async2sync.\cc:116:execute$12183  = 1'b1;
    // UUT.divider.$auto$async2sync.\cc:116:execute$12189  = 1'b1;
    UUT.divider.acc = 8'b00000000;
    UUT.divider.count = 17'b00000000000000000;
    UUT.divider.f_valid = 1'b0;
    UUT.divider.tick_ge = 1'b0;
    // UUT.edge_unit.$auto$async2sync.\cc:107:execute$12041  = 1'b0;
    // UUT.edge_unit.$auto$async2sync.\cc:116:execute$12039  = 1'b1;
    // UUT.edge_unit.$auto$async2sync.\cc:116:execute$12045  = 1'b1;
    UUT.edge_unit.counter = 16'b0000000000000000;
    UUT.edge_unit.f_valid = 1'b0;
    UUT.edge_unit.flag = 1'b0;
    UUT.edge_unit.prev = 1'b0;
    UUT.edge_unit.stamp = 16'b0000000000000000;
    UUT.exec_pend = 1'b0;
    UUT.f_valid = 1'b0;
    UUT.ir = 16'b0000000000000000;
    UUT.irq_hold = 1'b0;
    UUT.isr = 16'b0000000000000000;
    UUT.isr_cnt = 5'b00000;
    UUT.osr = 16'b0000000000000000;
    UUT.osr_cnt = 5'b00000;
    UUT.pc = 5'b00000;
    UUT.pins_oe = 8'b00000000;
    UUT.pins_out = 8'b00000000;
    UUT.refetch = 1'b0;
    // UUT.rx_fifo.$auto$async2sync.\cc:107:execute$11981  = 1'b0;
    // UUT.rx_fifo.$auto$async2sync.\cc:116:execute$11973  = 1'b1;
    // UUT.rx_fifo.$auto$async2sync.\cc:116:execute$11979  = 1'b1;
    // UUT.rx_fifo.$auto$async2sync.\cc:116:execute$11985  = 1'b1;
    UUT.rx_fifo._witness_.anyinit_procdff_11751 = 1'b0;
    UUT.rx_fifo.f_valid = 1'b0;
    UUT.rx_fifo.level = 3'b100;
    UUT.rx_fifo.rd = 2'b00;
    UUT.rx_fifo.wr = 2'b00;
    // UUT.toolkit.$auto$async2sync.\cc:107:execute$12113  = 1'b0;
    // UUT.toolkit.$auto$async2sync.\cc:116:execute$12105  = 1'b1;
    // UUT.toolkit.$auto$async2sync.\cc:116:execute$12111  = 1'b1;
    // UUT.toolkit.$auto$async2sync.\cc:116:execute$12117  = 1'b1;
    UUT.toolkit.crc = 16'b0000000000000000;
    UUT.toolkit.crc_en = 1'b0;
    UUT.toolkit.f_valid = 1'b0;
    UUT.toolkit.last_bit = 1'b0;
    UUT.toolkit.line_en = 1'b0;
    UUT.toolkit.line_st = 1'b0;
    UUT.toolkit.run = 4'b0000;
    UUT.toolkit.stuff_en = 1'b0;
    UUT.toolkit.stuff_err = 1'b0;
    // UUT.tx_fifo.$auto$async2sync.\cc:107:execute$11981  = 1'b0;
    // UUT.tx_fifo.$auto$async2sync.\cc:116:execute$11973  = 1'b1;
    // UUT.tx_fifo.$auto$async2sync.\cc:116:execute$11979  = 1'b1;
    // UUT.tx_fifo.$auto$async2sync.\cc:116:execute$11985  = 1'b1;
    UUT.tx_fifo._witness_.anyinit_procdff_11751 = 1'b0;
    UUT.tx_fifo.f_valid = 1'b0;
    UUT.tx_fifo.level = 3'b100;
    UUT.tx_fifo.rd = 2'b00;
    UUT.tx_fifo.wr = 2'b00;
    UUT.x = 16'b0000000000000000;
    UUT.y = 16'b0000000000000000;
    UUT.rx_fifo.mem[2'b00] = 16'b0000000000000000;
    UUT.rx_fifo.mem[2'b01] = 16'b0000000000000000;
    UUT.rx_fifo.mem[2'b10] = 16'b0000000000000000;
    UUT.tx_fifo.mem[2'b00] = 16'b1111111111111111;

    // state 0
    PI_wrap_top = 5'b00000;
    PI_in_shiftdir = 1'b0;
    PI_crc_align = 1'b0;
    PI_status_sel = 1'b0;
    PI_stuff_limit = 3'b000;
    PI_clkdiv_frac = 8'b00000000;
    PI_gpio_in = 32'b00000000000000000000000000000000;
    PI_sideset_count = 3'b000;
    PI_imem_rdata = 16'b1000000000000110;
    PI_rx_pop = 1'b0;
    PI_match_val = 16'b0000000000000000;
    PI_progbase = 6'b000000;
    PI_crc_poly = 16'b0000000000000000;
    PI_rst = 1'b1;
    PI_side_pindir = 1'b0;
    PI_clkdiv_int = 16'b0000000000000001;
    PI_edge_mode = 2'b00;
    PI_en = 1'b0;
    PI_force_valid = 1'b0;
    PI_irq_flags = 8'b00000000;
    PI_out_count = 4'b0000;
    PI_tx_push = 1'b0;
    PI_crc_len_m1 = 4'b1111;
    PI_flush = 1'b0;
    PI_stuff_mode = 1'b0;
    PI_out_shiftdir = 1'b0;
    PI_side_en = 1'b0;
    PI_edge_pin = 3'b000;
    PI_autopush = 1'b0;
    PI_jmp_pin = 3'b000;
    PI_autopull = 1'b0;
    PI_out_base = 3'b000;
    PI_tx_wdata = 16'b0000000000000000;
    PI_jmp_sel = 3'b000;
    PI_set_base = 3'b000;
    PI_wrap_bottom = 5'b00000;
    PI_in_base = 3'b000;
    PI_set_count = 3'b000;
    PI_status_n = 3'b000;
    PI_line_mode = 2'b00;
    PI_sideset_base = 3'b000;
    PI_win_in = 8'b00000000;
    PI_force_instr = 16'b0000000000000000;
    PI_pull_thresh = 4'b0000;
    PI_div_restart = 1'b0;
    PI_edge_period = 1'b0;
    PI_push_thresh = 4'b0000;
    PI_match_mask = 16'b0000000000000000;
    PI_stuff_pol = 1'b0;
    PI_restart = 1'b0;
    PI_crc_init = 16'b0000000000000001;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_wrap_top <= 5'b00000;
      PI_in_shiftdir <= 1'b0;
      PI_crc_align <= 1'b1;
      PI_status_sel <= 1'b0;
      PI_stuff_limit <= 3'b000;
      PI_clkdiv_frac <= 8'b11111111;
      PI_gpio_in <= 32'b00000000000000000000000000000000;
      PI_sideset_count <= 3'b000;
      PI_imem_rdata <= 16'b0100000001110000;
      PI_rx_pop <= 1'b0;
      PI_match_val <= 16'b1000000000000000;
      PI_progbase <= 6'b000000;
      PI_crc_poly <= 16'b0000000000000000;
      PI_rst <= 1'b0;
      PI_side_pindir <= 1'b0;
      PI_clkdiv_int <= 16'b0000000000000000;
      PI_edge_mode <= 2'b01;
      PI_en <= 1'b1;
      PI_force_valid <= 1'b1;
      PI_irq_flags <= 8'b01000000;
      PI_out_count <= 4'b0000;
      PI_tx_push <= 1'b1;
      PI_crc_len_m1 <= 4'b1011;
      PI_flush <= 1'b0;
      PI_stuff_mode <= 1'b0;
      PI_out_shiftdir <= 1'b1;
      PI_side_en <= 1'b0;
      PI_edge_pin <= 3'b001;
      PI_autopush <= 1'b1;
      PI_jmp_pin <= 3'b000;
      PI_autopull <= 1'b0;
      PI_out_base <= 3'b000;
      PI_tx_wdata <= 16'b1111111111111111;
      PI_jmp_sel <= 3'b000;
      PI_set_base <= 3'b000;
      PI_wrap_bottom <= 5'b00000;
      PI_in_base <= 3'b001;
      PI_set_count <= 3'b000;
      PI_status_n <= 3'b000;
      PI_line_mode <= 2'b00;
      PI_sideset_base <= 3'b000;
      PI_win_in <= 8'b10000001;
      PI_force_instr <= 16'b1000001000110000;
      PI_pull_thresh <= 4'b0010;
      PI_div_restart <= 1'b0;
      PI_edge_period <= 1'b0;
      PI_push_thresh <= 4'b0001;
      PI_match_mask <= 16'b1111111111111111;
      PI_stuff_pol <= 1'b0;
      PI_restart <= 1'b0;
      PI_crc_init <= 16'b0000000000000000;
    end

    // state 2
    if (cycle == 1) begin
      PI_wrap_top <= 5'b00000;
      PI_in_shiftdir <= 1'b1;
      PI_crc_align <= 1'b1;
      PI_status_sel <= 1'b1;
      PI_stuff_limit <= 3'b001;
      PI_clkdiv_frac <= 8'b00000000;
      PI_gpio_in <= 32'b00000000000000010000000000000001;
      PI_sideset_count <= 3'b000;
      PI_imem_rdata <= 16'b0110000000101111;
      PI_rx_pop <= 1'b0;
      PI_match_val <= 16'b0000000000000000;
      PI_progbase <= 6'b000000;
      PI_crc_poly <= 16'b0000000000000000;
      PI_rst <= 1'b0;
      PI_side_pindir <= 1'b0;
      PI_clkdiv_int <= 16'b0000000000000001;
      PI_edge_mode <= 2'b01;
      PI_en <= 1'b0;
      PI_force_valid <= 1'b0;
      PI_irq_flags <= 8'b00000000;
      PI_out_count <= 4'b0000;
      PI_tx_push <= 1'b1;
      PI_crc_len_m1 <= 4'b1111;
      PI_flush <= 1'b0;
      PI_stuff_mode <= 1'b1;
      PI_out_shiftdir <= 1'b1;
      PI_side_en <= 1'b1;
      PI_edge_pin <= 3'b110;
      PI_autopush <= 1'b1;
      PI_jmp_pin <= 3'b000;
      PI_autopull <= 1'b0;
      PI_out_base <= 3'b000;
      PI_tx_wdata <= 16'b0000000000000000;
      PI_jmp_sel <= 3'b000;
      PI_set_base <= 3'b000;
      PI_wrap_bottom <= 5'b00000;
      PI_in_base <= 3'b101;
      PI_set_count <= 3'b000;
      PI_status_n <= 3'b001;
      PI_line_mode <= 2'b10;
      PI_sideset_base <= 3'b000;
      PI_win_in <= 8'b01000000;
      PI_force_instr <= 16'b0110011010111000;
      PI_pull_thresh <= 4'b0010;
      PI_div_restart <= 1'b0;
      PI_edge_period <= 1'b1;
      PI_push_thresh <= 4'b0000;
      PI_match_mask <= 16'b1111111111111111;
      PI_stuff_pol <= 1'b0;
      PI_restart <= 1'b0;
      PI_crc_init <= 16'b0000000000000001;
    end

    // state 3
    if (cycle == 2) begin
      PI_wrap_top <= 5'b00000;
      PI_in_shiftdir <= 1'b1;
      PI_crc_align <= 1'b1;
      PI_status_sel <= 1'b1;
      PI_stuff_limit <= 3'b001;
      PI_clkdiv_frac <= 8'b00000000;
      PI_gpio_in <= 32'b00000000000000001000000010001010;
      PI_sideset_count <= 3'b000;
      PI_imem_rdata <= 16'b1000000000000010;
      PI_rx_pop <= 1'b1;
      PI_match_val <= 16'b0000000000000000;
      PI_progbase <= 6'b000000;
      PI_crc_poly <= 16'b1111111111111101;
      PI_rst <= 1'b0;
      PI_side_pindir <= 1'b0;
      PI_clkdiv_int <= 16'b0000000000000001;
      PI_edge_mode <= 2'b00;
      PI_en <= 1'b1;
      PI_force_valid <= 1'b0;
      PI_irq_flags <= 8'b00000001;
      PI_out_count <= 4'b0000;
      PI_tx_push <= 1'b1;
      PI_crc_len_m1 <= 4'b0000;
      PI_flush <= 1'b0;
      PI_stuff_mode <= 1'b0;
      PI_out_shiftdir <= 1'b0;
      PI_side_en <= 1'b0;
      PI_edge_pin <= 3'b011;
      PI_autopush <= 1'b1;
      PI_jmp_pin <= 3'b000;
      PI_autopull <= 1'b1;
      PI_out_base <= 3'b000;
      PI_tx_wdata <= 16'b0000000000000000;
      PI_jmp_sel <= 3'b000;
      PI_set_base <= 3'b000;
      PI_wrap_bottom <= 5'b00000;
      PI_in_base <= 3'b000;
      PI_set_count <= 3'b000;
      PI_status_n <= 3'b001;
      PI_line_mode <= 2'b01;
      PI_sideset_base <= 3'b000;
      PI_win_in <= 8'b00000000;
      PI_force_instr <= 16'b1111111111111111;
      PI_pull_thresh <= 4'b0000;
      PI_div_restart <= 1'b0;
      PI_edge_period <= 1'b0;
      PI_push_thresh <= 4'b1000;
      PI_match_mask <= 16'b1111111111111111;
      PI_stuff_pol <= 1'b1;
      PI_restart <= 1'b0;
      PI_crc_init <= 16'b1111111111111111;
    end

    // state 4
    if (cycle == 3) begin
      PI_wrap_top <= 5'b00000;
      PI_in_shiftdir <= 1'b0;
      PI_crc_align <= 1'b1;
      PI_status_sel <= 1'b1;
      PI_stuff_limit <= 3'b001;
      PI_clkdiv_frac <= 8'b00000000;
      PI_gpio_in <= 32'b00000000000000000000000000000100;
      PI_sideset_count <= 3'b000;
      PI_imem_rdata <= 16'b1111111111111111;
      PI_rx_pop <= 1'b1;
      PI_match_val <= 16'b1000000000000000;
      PI_progbase <= 6'b000000;
      PI_crc_poly <= 16'b1111111111111100;
      PI_rst <= 1'b0;
      PI_side_pindir <= 1'b0;
      PI_clkdiv_int <= 16'b0000000000000010;
      PI_edge_mode <= 2'b11;
      PI_en <= 1'b1;
      PI_force_valid <= 1'b1;
      PI_irq_flags <= 8'b00000100;
      PI_out_count <= 4'b0000;
      PI_tx_push <= 1'b1;
      PI_crc_len_m1 <= 4'b0000;
      PI_flush <= 1'b0;
      PI_stuff_mode <= 1'b0;
      PI_out_shiftdir <= 1'b0;
      PI_side_en <= 1'b0;
      PI_edge_pin <= 3'b101;
      PI_autopush <= 1'b1;
      PI_jmp_pin <= 3'b000;
      PI_autopull <= 1'b0;
      PI_out_base <= 3'b000;
      PI_tx_wdata <= 16'b0000000000000000;
      PI_jmp_sel <= 3'b000;
      PI_set_base <= 3'b000;
      PI_wrap_bottom <= 5'b00000;
      PI_in_base <= 3'b001;
      PI_set_count <= 3'b000;
      PI_status_n <= 3'b001;
      PI_line_mode <= 2'b10;
      PI_sideset_base <= 3'b000;
      PI_win_in <= 8'b00110001;
      PI_force_instr <= 16'b0110011001011111;
      PI_pull_thresh <= 4'b0000;
      PI_div_restart <= 1'b0;
      PI_edge_period <= 1'b0;
      PI_push_thresh <= 4'b0000;
      PI_match_mask <= 16'b1111111111111111;
      PI_stuff_pol <= 1'b0;
      PI_restart <= 1'b0;
      PI_crc_init <= 16'b1111111111111111;
    end

    // state 5
    if (cycle == 4) begin
      PI_wrap_top <= 5'b00000;
      PI_in_shiftdir <= 1'b0;
      PI_crc_align <= 1'b0;
      PI_status_sel <= 1'b0;
      PI_stuff_limit <= 3'b001;
      PI_clkdiv_frac <= 8'b00000000;
      PI_gpio_in <= 32'b00000000000000000000000000000000;
      PI_sideset_count <= 3'b110;
      PI_imem_rdata <= 16'b0000000000000000;
      PI_rx_pop <= 1'b1;
      PI_match_val <= 16'b1000000000000000;
      PI_progbase <= 6'b000000;
      PI_crc_poly <= 16'b0000000000000000;
      PI_rst <= 1'b0;
      PI_side_pindir <= 1'b0;
      PI_clkdiv_int <= 16'b0000000000000000;
      PI_edge_mode <= 2'b11;
      PI_en <= 1'b0;
      PI_force_valid <= 1'b0;
      PI_irq_flags <= 8'b10000000;
      PI_out_count <= 4'b0000;
      PI_tx_push <= 1'b0;
      PI_crc_len_m1 <= 4'b0000;
      PI_flush <= 1'b1;
      PI_stuff_mode <= 1'b0;
      PI_out_shiftdir <= 1'b0;
      PI_side_en <= 1'b1;
      PI_edge_pin <= 3'b010;
      PI_autopush <= 1'b0;
      PI_jmp_pin <= 3'b000;
      PI_autopull <= 1'b0;
      PI_out_base <= 3'b000;
      PI_tx_wdata <= 16'b1111111111111111;
      PI_jmp_sel <= 3'b000;
      PI_set_base <= 3'b000;
      PI_wrap_bottom <= 5'b00000;
      PI_in_base <= 3'b100;
      PI_set_count <= 3'b000;
      PI_status_n <= 3'b000;
      PI_line_mode <= 2'b10;
      PI_sideset_base <= 3'b000;
      PI_win_in <= 8'b11000000;
      PI_force_instr <= 16'b0000000000000000;
      PI_pull_thresh <= 4'b0000;
      PI_div_restart <= 1'b0;
      PI_edge_period <= 1'b0;
      PI_push_thresh <= 4'b0000;
      PI_match_mask <= 16'b1111111111111111;
      PI_stuff_pol <= 1'b0;
      PI_restart <= 1'b0;
      PI_crc_init <= 16'b0000000000000000;
    end

    // state 6
    if (cycle == 5) begin
      PI_wrap_top <= 5'b00000;
      PI_in_shiftdir <= 1'b0;
      PI_crc_align <= 1'b0;
      PI_status_sel <= 1'b0;
      PI_stuff_limit <= 3'b000;
      PI_clkdiv_frac <= 8'b00000000;
      PI_gpio_in <= 32'b00000000000000000000000000000000;
      PI_sideset_count <= 3'b000;
      PI_imem_rdata <= 16'b0000000000000000;
      PI_rx_pop <= 1'b0;
      PI_match_val <= 16'b0000000000000000;
      PI_progbase <= 6'b000000;
      PI_crc_poly <= 16'b0000000000000000;
      PI_rst <= 1'b0;
      PI_side_pindir <= 1'b0;
      PI_clkdiv_int <= 16'b0000000000000000;
      PI_edge_mode <= 2'b00;
      PI_en <= 1'b0;
      PI_force_valid <= 1'b0;
      PI_irq_flags <= 8'b00000000;
      PI_out_count <= 4'b0000;
      PI_tx_push <= 1'b0;
      PI_crc_len_m1 <= 4'b0000;
      PI_flush <= 1'b0;
      PI_stuff_mode <= 1'b0;
      PI_out_shiftdir <= 1'b0;
      PI_side_en <= 1'b0;
      PI_edge_pin <= 3'b000;
      PI_autopush <= 1'b0;
      PI_jmp_pin <= 3'b000;
      PI_autopull <= 1'b0;
      PI_out_base <= 3'b000;
      PI_tx_wdata <= 16'b0000000000000000;
      PI_jmp_sel <= 3'b000;
      PI_set_base <= 3'b000;
      PI_wrap_bottom <= 5'b00000;
      PI_in_base <= 3'b000;
      PI_set_count <= 3'b000;
      PI_status_n <= 3'b000;
      PI_line_mode <= 2'b00;
      PI_sideset_base <= 3'b000;
      PI_win_in <= 8'b00000000;
      PI_force_instr <= 16'b0000000000000000;
      PI_pull_thresh <= 4'b0000;
      PI_div_restart <= 1'b0;
      PI_edge_period <= 1'b0;
      PI_push_thresh <= 4'b0000;
      PI_match_mask <= 16'b0000000000000000;
      PI_stuff_pol <= 1'b0;
      PI_restart <= 1'b0;
      PI_crc_init <= 16'b0000000000000000;
    end

    genclock <= cycle < 6;
    cycle <= cycle + 1;
  end
endmodule
