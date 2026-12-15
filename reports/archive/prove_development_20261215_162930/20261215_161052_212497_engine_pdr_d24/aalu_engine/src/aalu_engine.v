//ENGINE CODE FILE
`default_nettype none

module aalu_engine #(
    parameter [1:0] ENGINE_ID = 2'd0,     // used by relative IRQ indices
    parameter integer DATA_WIDTH = 16,
    parameter integer FIFO_DEPTH = 4,
    parameter integer FIFO_LEVEL_WIDTH = $clog2(FIFO_DEPTH+1)
) (
    input wire        clk,
    input wire        rst,              // synchronous, active high: full reset
    // ---------------- control strobes from the host (CTRL register) --------
    input wire        en,               // engine runs (divider produces ticks)
    input wire        restart,          // clear internal state (not pins/FIFOs)
    input wire        div_restart,      // restart the clock divider phase
    input wire        flush,            // empty both FIFOs
    // ---------------- configuration (from the register file) ---------------
    input wire [15:0] clkdiv_int,       // 0 means 65536
    input wire [7:0]  clkdiv_frac,
    input wire [4:0]  wrap_bottom,
    input wire [4:0]  wrap_top,
    input wire        side_en,
    input wire        side_pindir,
    input wire [2:0]  jmp_sel,
    input wire        status_sel,
    input wire        autopush,
    input wire        autopull,
    input wire        in_shiftdir,      // 1 = shift right
    input wire        out_shiftdir,     // 1 = shift right
    input wire [3:0]  push_thresh,      // 0 means 16
    input wire [3:0]  pull_thresh,      // 0 means 16
    input wire [2:0]  status_n,
    input wire [2:0]  out_base,
    input wire [3:0]  out_count,
    input wire [2:0]  set_base,
    input wire [2:0]  set_count,
    input wire [2:0]  sideset_base,
    input wire [2:0]  sideset_count,
    input wire [2:0]  in_base,
    input wire [2:0]  jmp_pin,
    input wire [5:0]  progbase,
    input wire [3:0]  crc_len_m1,       // CRC length minus 1
    input wire        crc_align,        // 1 = left-align CRC on read
    input wire [1:0]  line_mode,        // 1 NRZI, 2 NRZI-1
    input wire [2:0]  stuff_limit,      // 0 means 8
    input wire        stuff_mode,       // 0 polarity, 1 equal bits
    input wire        stuff_pol,
    input wire [2:0]  edge_pin,
    input wire        edge_period,
    input wire [1:0]  edge_mode,
    input wire [DATA_WIDTH-1:0] crc_poly,
    input wire [DATA_WIDTH-1:0] crc_init,
    input wire [DATA_WIDTH-1:0] match_val,
    input wire [DATA_WIDTH-1:0] match_mask,
    // ---------------- instruction memory (prefetch port) -------------------
    output wire [5:0]  fetch_addr,       // physical address read this clock
    input wire [15:0] imem_rdata,       // = imem[fetch_addr], combinational
    // ---------------- host side: forced instruction and FIFOs --------------
    input wire        force_valid,      // host wrote INSTR
    input wire [15:0] force_instr,
    input wire        tx_push,          // host writes the FIFO register
    input wire [DATA_WIDTH-1:0] tx_wdata,
    input wire        rx_pop,           // host reads the FIFO register
    output wire [DATA_WIDTH-1:0] rx_rdata,         // head of the RX FIFO (0 when empty)
    output wire [FIFO_LEVEL_WIDTH-1:0] tx_level,
    output wire [FIFO_LEVEL_WIDTH-1:0] rx_level,
    // ---------------- pins ---------------------------------------------------
    input wire [7:0]  win_in,           // synchronised window inputs
    input wire [31:0] gpio_in,          // all GPIOs, for WAIT GPIO
    output reg [7:0]  pins_out,         // window-relative output values
    output reg [7:0]  pins_oe,          // window-relative output enables
    // ---------------- shared IRQ flags ---------------------------------------
    input wire [7:0]  irq_flags,
    output reg [7:0]  irq_set,
    output reg [7:0]  irq_clr,
    // ---------------- status ---------------------------------------------------
    output wire [4:0]  pc_out,
    output wire [7:0]  tstat             // toolkit flags + TCTL levels for TSTAT
);

    localparam INSTR_WIDTH = 16, PC_WIDTH = 5, PIN_COUNT = 8, SHIFT_CNT_WIDTH = 5;
    // DATA_WIDTH is currently supported at 16 only (ISA shift/CRC fields).
    // FIFO_DEPTH >= 1; FIFO_LEVEL_WIDTH must equal $clog2(FIFO_DEPTH+1).
    // ISA constants
    localparam [2:0] OPC_JMP       = 3'b000,
        OPC_WAIT      = 3'b001,
        OPC_IN        = 3'b010,
        OPC_OUT       = 3'b011,
        OPC_PUSH_PULL = 3'b100,
        OPC_MOV       = 3'b101,
        OPC_IRQ       = 3'b110,
        OPC_SET       = 3'b111;



    

    localparam [2:0] JMP_ALWAYS = 3'd0, JMP_NOT_X = 3'd1, JMP_X_DEC = 3'd2, JMP_NOT_Y = 3'd3, JMP_Y_DEC = 3'd4, JMP_X_NE_Y = 3'd5, JMP_PIN = 3'd6, JMP_NOT_OSRE = 3'd7;
    localparam [2:0] IN_PINS = 3'd0, IN_X = 3'd1, IN_Y = 3'd2, IN_NULL = 3'd3, IN_CRC = 3'd4, IN_STAMP = 3'd5, IN_ISR = 3'd6, IN_OSR = 3'd7;
    localparam [2:0] OUT_PINS = 3'd0, OUT_X = 3'd1, OUT_Y = 3'd2, OUT_NULL = 3'd3, OUT_PINDIRS = 3'd4, OUT_PC = 3'd5, OUT_ISR = 3'd6, OUT_EXEC = 3'd7;
    localparam [2:0] MOV_SRC_PINS = 3'd0, MOV_SRC_X = 3'd1, MOV_SRC_Y = 3'd2, MOV_SRC_NULL = 3'd3, MOV_SRC_CRC = 3'd4, MOV_SRC_STATUS = 3'd5, MOV_SRC_ISR = 3'd6, MOV_SRC_OSR = 3'd7;
    localparam [2:0] MOV_DST_PINS = 3'd0, MOV_DST_X = 3'd1, MOV_DST_Y = 3'd2, MOV_DST_CRC = 3'd3, MOV_DST_EXEC = 3'd4, MOV_DST_PC = 3'd5, MOV_DST_ISR = 3'd6, MOV_DST_OSR = 3'd7;
    localparam [2:0] SET_PINS = 3'd0, SET_X = 3'd1, SET_Y = 3'd2, SET_RESERVED = 3'd3, SET_PINDIRS = 3'd4, SET_TCTL = 3'd5;
    localparam [1:0] WAIT_GPIO=0, WAIT_PIN=1, WAIT_IRQ=2, WAIT_FLAG=3;
    localparam [1:0] MOV_INVERT=1, MOV_REVERSE=2;
    // Architectural state 
    reg [PC_WIDTH-1:0]  pc;                       // local PC of the instruction in ir
    reg [INSTR_WIDTH-1:0] ir;                       // prefetched instruction register
    reg        refetch;                  // one-clock bubble after OUT/MOV PC
    reg [DATA_WIDTH-1:0] x, y, isr, osr;
    reg [SHIFT_CNT_WIDTH-1:0]  isr_cnt, osr_cnt;         // 0..16
    reg [4:0]  delay_cnt;
    reg        exec_pend;                // ir holds an EXEC'd instruction, not imem[pc]
    reg        irq_hold;                 // IRQ SET+WAIT is waiting
    wire [DATA_WIDTH-1:0] tx_head;
    wire [FIFO_LEVEL_WIDTH-1:0] tx_lvl, rx_lvl;
    // Link-layer toolkit
    wire [DATA_WIDTH-1:0] crc;
    wire        crc_en, stuff_en, line_en; // TCTL level bits
    wire [3:0]  run;                       // run counter of the stuffer
    wire        last_bit;                  // last stream bit (for equal mode)
    wire        stuff_err;                 // sticky stuff error
    wire        line_st;                   // current NRZI line level
    // Edge timestamp unit
    wire [DATA_WIDTH-1:0] stamp;
    wire edge_flag;

    // Small helpers (pure functions, used by the next-state block)
    // Mask with the low n bits set, n = 0..16.
    function automatic [DATA_WIDTH-1:0] lomask(input [4:0] n);
        lomask = (n >= DATA_WIDTH) ? {DATA_WIDTH{1'b1}} : ({DATA_WIDTH{1'b1}} >> (DATA_WIDTH-n));
    endfunction

    // Datapath bit reverse for MOV '::'.
    function automatic [DATA_WIDTH-1:0] bitrev(input [DATA_WIDTH-1:0] v);
        reg [DATA_WIDTH-1:0] res;
        integer k;
        begin
        for (k = 0; k < DATA_WIDTH; k++) begin
            res[k] = v[DATA_WIDTH - 1 - k];
        end
        bitrev = res;
        end
    endfunction

    function automatic [SHIFT_CNT_WIDTH-1:0] sat_add(input [SHIFT_CNT_WIDTH-1:0] a, input [SHIFT_CNT_WIDTH-1:0] b);
        reg [SHIFT_CNT_WIDTH:0] sum;
        begin
            sum = {1'b0,a} + {1'b0,b};
            sat_add = (sum > 16) ? 5'd16 : sum[SHIFT_CNT_WIDTH-1:0];
        end
    endfunction

    // Rotate the 8-bit window right by s, so that bit 0 is window pin s.
    function automatic [7:0] rotr8(input [7:0] v, input [2:0] s);
        rotr8 = (v >> s) | (v << (4'd8 - {1'b0, s}));
    endfunction

    // Derived, purely combinational values
    wire [DATA_WIDTH-1:0] crc_next_bit;
    wire decoded_bit, encoded_bit, stuff_bit;
    wire [3:0] data_run;
    wire [DATA_WIDTH-1:0] crc_mask;
    wire [DATA_WIDTH-1:0] crc_read;
    wire [4:0]  push_thr;
    wire [4:0]  pull_thr;
    wire [3:0]  stuff_lim;
    wire        tx_empty;
    wire        tx_full;
    wire        rx_empty;
    wire        rx_full;
    wire [7:0]  win_rot;
    wire        stuff_slot;
    wire [7:0]  tflags;
    wire        jmp_cond;
    wire        tick;
    wire        exec_now;

    // CRC as seen by IN CRC / MOV src CRC: right- or left-aligned.
    assign push_thr   = (push_thresh == 4'd0) ? 5'd16 : {1'b0, push_thresh};
    assign pull_thr   = (pull_thresh == 4'd0) ? 5'd16 : {1'b0, pull_thresh};
    assign win_rot    = rotr8(win_in, in_base);     // IN PINS / WAIT PIN view

    assign tflags = {
        3'b000,
        (crc == {DATA_WIDTH{1'b0}}),                      // 4 CRC_ZERO
        edge_flag,                                        // 3 EDGE
        stuff_err,                                        // 2 STUFF_ERR
        stuff_slot,                                       // 1 STUFF_SLOT
        (((isr ^ match_val) & match_mask) == {DATA_WIDTH{1'b0}}) // 0 MATCH
    };
    // JMP PIN condition: JMP_SEL 0 is the raw window pin, k > 0 is flag k-1.
    assign jmp_cond = (jmp_sel == 3'd0) ? win_in[jmp_pin] : tflags[jmp_sel - 3'd1];

    // Divider tick is supplied by aalu_clkdiv.
    // The comparison "div_cnt >= period - 1" is computed one clock ahead
    // (tick_ge, see the register block) because it is a long carry chain and
    // 'tick' gates every instruction: computing it here would put the chain
    // at the start of the critical path.

    // An instruction is evaluated on a tick with no pending delay or refetch.
    // While the engine is disabled, a pending EXEC (from the host's INSTR
    // register) runs on the next clock instead, like pio_sm_exec() on a
    // stopped RP2040 state machine: this is how the host sets up pins and the
    // start PC before enabling an engine.
    assign exec_now = !rst && !restart && !flush &&
                      ((tick && (delay_cnt == 5'd0) && !refetch) || (!en && exec_pend));

    // ---------------- instruction decode ----------------------------------
    // The instruction register holds either the prefetched imem[pc] or an
    // EXEC'd instruction (OUT/MOV EXEC, host INSTR), so decode never needs a
    // multiplexer in front of it.
    wire [2:0] opc;
    wire [4:0]  dsf;
    wire [2:0]  f1;
    wire [4:0]  f2;
    wire [4:0]  nbits;
    wire [2:0]  ss;
    wire [4:0]  dly;
    wire [4:0]  ss_raw;
    wire        ss_do;
    wire [2:0]  ss_n;
    wire [2:0]  irq_idx;
    wire        tool_any;
    wire        stream_in;
    wire        stream_out;

    assign opc   = ir[15:13];
    assign dsf   = ir[12:8];
    assign f1    = ir[7:5];
    assign f2    = ir[4:0];
    assign nbits = (f2 == 5'd0 || f2 > 5'd16) ? 5'd16 : f2;
    // Split the delay/side-set field.
    assign ss       = (sideset_count > 3'd5) ? 3'd5 : sideset_count;
    assign dly      = dsf & ((5'd1 << (3'd5 - ss)) - 5'd1);
    assign ss_raw   = dsf >> (3'd5 - ss);
    assign ss_do    = (ss == 0) ? 1'b0 : (!side_en || ss_raw[ss - 3'd1]);
    assign ss_n     = (side_en && ss != 0) ? ss - 3'd1 : ss;
    // IRQ index with the optional relative offset (bit 4).
    assign irq_idx  = f2[4] ? {f2[2], f2[1:0] + ENGINE_ID} : f2[2:0];
    // Stream IN/OUT: single-bit pin transfer with any toolkit feature enabled.
    assign tool_any   = crc_en | stuff_en | line_en;
    assign stream_in  = (opc == OPC_IN)  && (f1 == IN_PINS) && (nbits == 5'd1) && tool_any;
    assign stream_out = (opc == OPC_OUT) && (f1 == OUT_PINS) && (nbits == 5'd1) && tool_any;

    // Next-state block
    reg [PC_WIDTH-1:0]  pc_n;          // next local PC, also drives the fetch address
    reg [PC_WIDTH-1:0]  pc_reg_n;      // value stored in pc (differs on a redirect)
    reg        refetch_n;
    reg [DATA_WIDTH-1:0] x_n, y_n, isr_n, osr_n, crc_n;
    reg [INSTR_WIDTH-1:0] exec_val;
    reg        exec_load;     // load exec_val into ir at the clock edge
    reg [SHIFT_CNT_WIDTH-1:0]  isr_cnt_n, osr_cnt_n, delay_n;
    reg        exec_pend_n, irq_hold_n;
    reg [PIN_COUNT-1:0]  pins_out_n, pins_oe_n;
    reg        crc_en_n, stuff_en_n, line_en_n, last_n, err_n, line_n;
    reg [3:0]  run_n;
    reg        do_push, do_pop, stamp_rd;
    reg [DATA_WIDTH-1:0] push_val;

    // Scratch variables of the execute step
    reg        stall, jump, redirect, complete;
    reg [PC_WIDTH-1:0]  jtarget;
    reg [DATA_WIDTH-1:0] src, data, sh;
    reg [SHIFT_CNT_WIDTH-1:0]  k, cnt_new;
    reg        b, r, lvl, sbit;

    integer i;
    always @* begin
        // ---------- default: everything keeps its value ------------------
        x_n = x; y_n = y; isr_n = isr; osr_n = osr;
        isr_cnt_n = isr_cnt; osr_cnt_n = osr_cnt;
        exec_val = ir; exec_load = 1'b0; exec_pend_n = exec_pend;
        irq_hold_n = irq_hold; refetch_n = 1'b0;
        pins_out_n = pins_out; pins_oe_n = pins_oe;
        crc_n = crc; crc_en_n = crc_en; stuff_en_n = stuff_en; line_en_n = line_en;
        run_n = run; last_n = last_bit; err_n = stuff_err; line_n = line_st;
        do_push = 1'b0; do_pop = 1'b0; push_val = 16'd0; stamp_rd = 1'b0;
        irq_set = 8'd0; irq_clr = 8'd0;
        stall = 1'b0; jump = 1'b0; redirect = 1'b0; jtarget = f2;
        src = 16'd0; data = 16'd0; sh = 16'd0; k = 5'd0; cnt_new = 5'd0;
        b = 1'b0; r = 1'b0; lvl = 1'b0; sbit = 1'b0;

        // ---------- delay countdown (runs on ticks, even during refetch) --
        delay_n = (tick && delay_cnt != 5'd0) ? delay_cnt - 5'd1 : delay_cnt;

        // ---------- execute one instruction -------------------------------
        if (exec_now) begin
            case (opc)
            // ------------------------------------------------ JMP
            OPC_JMP: begin
                case (f1)
                JMP_ALWAYS: jump = 1'b1;
                JMP_NOT_X: jump = (x == 16'd0);
                JMP_X_DEC: begin jump = (x != 16'd0); x_n = x - 16'd1; end
                JMP_NOT_Y: jump = (y == 16'd0);
                JMP_Y_DEC: begin jump = (y != 16'd0); y_n = y - 16'd1; end
                JMP_X_NE_Y: jump = (x != y);
                JMP_PIN: jump = jmp_cond;
                JMP_NOT_OSRE: jump = (osr_cnt < pull_thr);
                endcase
            end
            // ------------------------------------------------ WAIT
            OPC_WAIT: begin
                case (f1[1:0])
                WAIT_GPIO: stall = (gpio_in[f2]      != f1[2]);
                WAIT_PIN: stall = (win_rot[f2[2:0]] != f1[2]);
                WAIT_IRQ: begin
                    stall = (irq_flags[irq_idx] != f1[2]);
                    if (!stall && f1[2]) irq_clr[irq_idx] = 1'b1;   // WAIT 1 IRQ clears
                end
                WAIT_FLAG: stall = (tflags[f2[2:0]]  != f1[2]);
                endcase
            end
            // ------------------------------------------------ IN
            OPC_IN: begin
                if (stream_in) begin
                    // Stream IN: decode the line, then drop or keep the bit.
                    r = win_rot[0];
                    b = decoded_bit;
                end
                if (stream_in && stuff_slot) begin
                    // Stuff bit: dropped. Flag an error if it has the wrong value.
                    sbit = stuff_bit;
                    if (b != sbit) err_n = 1'b1;
                    run_n  = stuff_mode ? 4'd1 : {3'd0, (b == stuff_pol)};
                    last_n = b;
                    if (line_en) line_n = r;
                end else begin
                    // Normal IN (a data stream bit is a 1-bit IN of 'b').
                    case (f1)
                    IN_PINS: src = stream_in ? {{(DATA_WIDTH-1){1'b0}}, b} : {8'd0, win_rot};
                    IN_X: src = x;
                    IN_Y: src = y;
                    IN_CRC: src = crc_read;
                    IN_STAMP: src = stamp;
                    IN_ISR: src = isr;
                    IN_OSR: src = osr;
                    default: src = 16'd0;
                    endcase
                    src     = src & lomask(nbits);
                    cnt_new = sat_add(isr_cnt, nbits);
                    if (nbits == 5'd16)   sh = src;
                    else if (in_shiftdir) sh = (isr >> nbits) | (src << (5'd16 - nbits));
                    else                  sh = (isr << nbits) | src;
                    if (autopush && cnt_new >= push_thr && rx_full) begin
                        stall = 1'b1;                       // wait for FIFO space
                    end else begin
                        if (autopush && cnt_new >= push_thr) begin
                            do_push = 1'b1; push_val = sh;
                            isr_n = 16'd0; isr_cnt_n = 5'd0;
                        end else begin
                            isr_n = sh; isr_cnt_n = cnt_new;
                        end
                        if (f1 == IN_STAMP) stamp_rd = 1'b1;    // reading STAMP clears EDGE
                        if (stream_in) begin
                            if (stuff_en) begin
                                run_n  = data_run;
                                last_n = b;
                            end
                            if (crc_en)  crc_n  = crc_next_bit;
                            if (line_en) line_n = r;
                        end
                    end
                end
            end
            // ------------------------------------------------ OUT
            OPC_OUT: begin
                if (stream_out && stuff_slot) begin
                    // Stuff slot: send the stuff bit, leave the OSR alone.
                    sbit   = stuff_bit;
                    run_n  = stuff_mode ? 4'd1 : 4'd0;
                    last_n = sbit;
                    lvl    = sbit;
                    lvl = encoded_bit;
                    if (line_en) line_n = lvl;
                    pins_out_n[out_base] = lvl;
                end else begin
                    src = osr; k = osr_cnt;
                    if (autopull && osr_cnt >= pull_thr) begin
                        if (tx_empty) stall = 1'b1;          // wait for host data
                        else begin src = tx_head; k = 5'd0; do_pop = 1'b1; end
                    end
                    if (!stall) begin
                        if (out_shiftdir) begin
                            data = src & lomask(nbits);
                            sh   = (nbits == 5'd16) ? 16'd0 : (src >> nbits);
                        end else begin
                            data = (nbits == 5'd16) ? src : (src >> (5'd16 - nbits));
                            sh   = (nbits == 5'd16) ? 16'd0 : (src << nbits);
                        end
                        osr_n     = sh;
                        osr_cnt_n = sat_add(k, nbits);
                        if (stream_out) begin
                            // Data stream bit: count it, CRC it, line-code it.
                            b = data[0];
                            if (stuff_en) begin
                                run_n  = data_run;
                                last_n = b;
                            end
                            if (crc_en) crc_n = crc_next_bit;
                            lvl = b;
                            lvl = encoded_bit;
                            if (line_en) line_n = lvl;
                            pins_out_n[out_base] = lvl;
                        end else begin
                            case (f1)
                            OUT_PINS: for (i = 0; i < 8; i++)
                                      if (i < out_count) pins_out_n[(out_base + i) % 8] = data[i];
                            OUT_X: x_n = data;
                            OUT_Y: y_n = data;
                            OUT_NULL: ;
                            OUT_PINDIRS: for (i = 0; i < 8; i++)
                                      if (i < out_count) pins_oe_n[(out_base + i) % 8] = data[i];
                            OUT_PC: begin redirect = 1'b1; jtarget = data[4:0]; end
                            OUT_ISR: begin isr_n = data; isr_cnt_n = nbits; end
                            OUT_EXEC: begin exec_val = data; end
                            endcase
                        end
                    end
                end
            end
            // ------------------------------------------------ PUSH / PULL
            OPC_PUSH_PULL: begin
                if (!f1[2]) begin                                   // PUSH
                    if (f1[1] && isr_cnt < push_thr) ;              // IfFull: not yet
                    else if (rx_full) begin
                        if (f1[0]) stall = 1'b1;                    // Block
                        else begin isr_n = 16'd0; isr_cnt_n = 5'd0; end
                    end else begin
                        do_push = 1'b1; push_val = isr;
                        isr_n = 16'd0; isr_cnt_n = 5'd0;
                    end
                end else begin                                      // PULL
                    if (f1[1] && osr_cnt < pull_thr) ;              // IfEmpty: not yet
                    else if (tx_empty) begin
                        if (f1[0]) stall = 1'b1;                    // Block
                        else begin osr_n = x; osr_cnt_n = 5'd0; end // NoBlock: OSR = X
                    end else begin
                        osr_n = tx_head; osr_cnt_n = 5'd0; do_pop = 1'b1;
                    end
                end
            end
            // ------------------------------------------------ MOV
            OPC_MOV: begin
                case (f2[2:0])
                MOV_SRC_PINS: src = {8'd0, win_rot};
                MOV_SRC_X: src = x;
                MOV_SRC_Y: src = y;
                MOV_SRC_NULL: src = 16'd0;
                MOV_SRC_CRC: src = crc_read;
                MOV_SRC_STATUS: src = (((status_sel ? rx_lvl : tx_lvl) < status_n) ? 16'hFFFF : 16'd0);
                MOV_SRC_ISR: src = isr;
                MOV_SRC_OSR: src = osr;
                endcase
                case (f2[4:3])
                MOV_INVERT: src = ~src;
                MOV_REVERSE: src = bitrev(src);
                default: ;
                endcase
                case (f1)
                MOV_DST_PINS: for (i = 0; i < 8; i++)
                          if (i < out_count) pins_out_n[(out_base + i) % 8] = src[i];
                MOV_DST_X: x_n = src;
                MOV_DST_Y: y_n = src;
                MOV_DST_CRC: crc_n = src & crc_mask;
                MOV_DST_EXEC: exec_val = src;
                MOV_DST_PC: begin redirect = 1'b1; jtarget = src[4:0]; end
                MOV_DST_ISR: begin isr_n = src; isr_cnt_n = 5'd0; end
                MOV_DST_OSR: begin osr_n = src; osr_cnt_n = 5'd0; end
                endcase
            end
            // ------------------------------------------------ IRQ
            OPC_IRQ: begin
                if (f1[1]) irq_clr[irq_idx] = 1'b1;                 // Clear
                else if (!irq_hold) begin
                    irq_set[irq_idx] = 1'b1;                        // Set
                    if (f1[0]) begin irq_hold_n = 1'b1; stall = 1'b1; end
                end else begin                                      // waiting
                    if (irq_flags[irq_idx]) stall = 1'b1;
                    else irq_hold_n = 1'b0;
                end
            end
            // ------------------------------------------------ SET
            OPC_SET: begin
                case (f1)
                SET_PINS: for (i = 0; i < 5; i++)
                          if (i < set_count) pins_out_n[(set_base + i) % 8] = f2[i];
                SET_X: x_n = {11'd0, f2};
                SET_Y: y_n = {11'd0, f2};
                SET_PINDIRS: for (i = 0; i < 5; i++)
                          if (i < set_count) pins_oe_n[(set_base + i) % 8] = f2[i];
                SET_TCTL: begin                                         // TCTL
                    crc_en_n = f2[0]; stuff_en_n = f2[1]; line_en_n = f2[2];
                    if (f2[3]) crc_n = crc_init & crc_mask;
                    if (f2[4]) begin run_n = 4'd0; last_n = 1'b1; err_n = 1'b0; line_n = 1'b1; end
                end
                default: ;
                endcase
            end
            endcase

            // ---------- side-set: applied on every evaluated tick, wins over
            //            the instruction's own pin writes
            if (ss_do) for (i = 0; i < 5; i++)
                if (i < ss_n) begin
                    if (side_pindir) pins_oe_n [(sideset_base + i) % 8] = ss_raw[i];
                    else             pins_out_n[(sideset_base + i) % 8] = ss_raw[i];
                end

            // ---------- completion: delay, EXEC, PC --------------------------
            complete = !stall;
            if (complete) begin
                // EXEC-type instructions ignore their delay and arm exec_pend.
                if ((opc == OPC_OUT && f1 == OUT_EXEC && !stream_out) || (opc == OPC_MOV && f1 == MOV_DST_EXEC)) begin
                    delay_n = 5'd0; exec_pend_n = 1'b1; exec_load = 1'b1;
                end else begin
                    delay_n = dly;  exec_pend_n = 1'b0;
                end
            end
        end else begin
            complete = 1'b0;
        end

        // ---------- next PC (drives the prefetch address) -------------------
        if (!complete || redirect) pc_n = pc;          // hold, or bubble
        else if (jump)              pc_n = jtarget;
        else if (exec_pend)         pc_n = pc;         // an EXEC'd instruction
        else if (pc == wrap_top)    pc_n = wrap_bottom;
        else                        pc_n = pc + 5'd1;
        pc_reg_n  = (complete && redirect) ? jtarget : pc_n;
        refetch_n = complete && redirect;

        // ---------- host forced instruction overrides EXEC state ----------
        if (force_valid) begin exec_pend_n = 1'b1; exec_val = force_instr; exec_load = 1'b1; end
    end

    // Prefetch address: on restart fetch local 0, during a refetch the
    // redirected PC, otherwise the computed next PC.
    assign fetch_addr = progbase + {1'b0, ((rst || restart) ? 5'd0 : (refetch ? pc : pc_n))};

    // Register block

    always @(posedge clk) begin
        if (rst || restart) begin
            // ---- engine-internal state: cleared by reset and by RESTART ----
            pc <= 5'd0; refetch <= 1'b0;
            x <= 16'd0; y <= 16'd0; isr <= 16'd0; osr <= 16'd0;
            isr_cnt <= 5'd0; osr_cnt <= 5'd16; delay_cnt <= 5'd0;
            exec_pend <= 1'b0; irq_hold <= 1'b0;
        end else begin
            pc <= pc_reg_n; refetch <= refetch_n;
            x <= x_n; y <= y_n; isr <= isr_n; osr <= osr_n;
            isr_cnt <= isr_cnt_n; osr_cnt <= osr_cnt_n; delay_cnt <= delay_n;
            exec_pend <= exec_pend_n; irq_hold <= irq_hold_n;
        end

        // ---- instruction register: an EXEC'd instruction, the same EXEC'd
        //      instruction while it is still pending, or the prefetched word
        if (rst || restart)     ir <= imem_rdata;
        else if (exec_load)     ir <= exec_val;
        else if (exec_pend_n)   ir <= ir;
        else                    ir <= imem_rdata;

        // ---- pins: kept on RESTART, cleared only by reset --------------------
        if (rst) begin pins_out <= 8'd0; pins_oe <= 8'd0; end
        else if (!restart) begin pins_out <= pins_out_n; pins_oe <= pins_oe_n; end

    end

    wire [DATA_WIDTH-1:0] stream_source = (autopull && osr_cnt >= pull_thr) ? tx_head : osr;
    wire stream_data_bit = stream_in ? decoded_bit : (out_shiftdir ? stream_source[0] : stream_source[DATA_WIDTH-1]);
    aalu_toolkit #(.DATA_WIDTH(DATA_WIDTH)) toolkit (
        .clk(clk), .rst(rst || restart), .crc_init(crc_init), .crc_poly(crc_poly),
        .crc_len_m1(crc_len_m1), .crc_align(crc_align), .line_mode(line_mode),
        .stuff_limit(stuff_limit), .stuff_mode(stuff_mode), .stuff_pol(stuff_pol),
        .raw_bit(win_rot[0]), .data_bit(stream_data_bit),
        .encode_bit(stuff_slot ? stuff_bit : stream_data_bit),
        .crc_n(crc_n), .crc_en_n(crc_en_n), .stuff_en_n(stuff_en_n), .line_en_n(line_en_n),
        .run_n(run_n), .last_n(last_n), .err_n(err_n), .line_n(line_n),
        .crc(crc), .crc_en(crc_en), .stuff_en(stuff_en), .line_en(line_en),
        .run(run), .last_bit(last_bit), .stuff_err(stuff_err), .line_st(line_st),
        .crc_mask(crc_mask), .crc_read(crc_read), .stuff_lim(stuff_lim), .stuff_slot(stuff_slot),
        .crc_next_bit(crc_next_bit), .decoded_bit(decoded_bit), .encoded_bit(encoded_bit),
        .stuff_bit(stuff_bit), .data_run(data_run));
    aalu_edge #(.DATA_WIDTH(DATA_WIDTH)) edge_unit (.clk(clk), .rst(rst || restart), .pin(win_in[edge_pin]), .mode(edge_mode), .period_mode(edge_period), .read_stamp(stamp_rd), .stamp(stamp), .flag(edge_flag));
    aalu_clkdiv divider (.clk(clk), .rst(rst), .en(en), .restart(restart), .div_restart(div_restart), .div_int(clkdiv_int), .div_frac(clkdiv_frac), .tick(tick));
    aalu_fifo #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(FIFO_DEPTH)) tx_fifo (
        .clk(clk), .rst(rst), .flush(flush), .push(tx_push), .pop(do_pop && !restart),
        .wdata(tx_wdata), .rdata(tx_head), .empty(tx_empty), .full(tx_full), .level(tx_lvl));
    aalu_fifo #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(FIFO_DEPTH)) rx_fifo (
        .clk(clk), .rst(rst), .flush(flush), .push(do_push && !restart), .pop(rx_pop),
        .wdata(push_val), .rdata(rx_rdata), .empty(rx_empty), .full(rx_full), .level(rx_lvl));
    // Outputs
    assign tx_level = tx_lvl;
    assign rx_level = rx_lvl;
    assign pc_out   = pc;
    assign tstat    = {line_en, stuff_en, crc_en, tflags[4:0]};


`ifdef FORMAL
reg f_valid = 0;
always @(posedge clk) begin
 f_valid <= 1;
 if (!f_valid) assume(rst);
 if (f_valid) begin
  assert(tx_level <= FIFO_DEPTH && rx_level <= FIFO_DEPTH);
  assert(isr_cnt <= 16 && osr_cnt <= 16);
  assert(!(do_pop && tx_empty)); assert(!(do_push && rx_full));
  assert((irq_set & irq_clr)==0);
  if (!exec_now) assert(!do_push && !do_pop && irq_set==0 && irq_clr==0);
  if (sideset_count==0) assert(!ss_do && ss_n==0);
  if ($past(rst || restart)) begin
   assert(pc==0 && x==0 && y==0 && isr==0 && osr==0);
   assert(isr_cnt==0 && osr_cnt==16 && delay_cnt==0 && !exec_pend && !refetch);
  end
  if ($past(rst)) assert(pins_out==0 && pins_oe==0);
  if ($past(restart && !rst)) assert(pins_out==$past(pins_out) && pins_oe==$past(pins_oe));
  if ($past(rst || flush)) assert(tx_level==0 && rx_level==0);
  if ($past(!rst && !restart)) begin
   if ($past(!exec_now || stall)) assert(pc==$past(pc));
   if ($past(!exec_now)) begin assert(x==$past(x) && y==$past(y) && isr==$past(isr) && osr==$past(osr)); assert(pins_out==$past(pins_out) && pins_oe==$past(pins_oe)); end
   if ($past(force_valid)) assert(exec_pend && ir==$past(force_instr));
   if ($past(exec_now && opc==OPC_SET && f1==SET_X)) assert(x=={11'd0,$past(f2)});
   if ($past(exec_now && opc==OPC_SET && f1==SET_Y)) assert(y=={11'd0,$past(f2)});
   if ($past(exec_now && opc==OPC_JMP && f1==JMP_ALWAYS)) assert(pc==$past(f2));
   if ($past(complete && !jump && !redirect && !exec_pend)) assert(pc==($past(pc)==$past(wrap_top) ? $past(wrap_bottom) : $past(pc)+5'd1));
   if ($past(exec_now && opc==OPC_WAIT && stall)) assert(x==$past(x) && y==$past(y) && isr==$past(isr) && osr==$past(osr));
  end
  cover(exec_now && stall); cover(exec_now && ss_do && stall);
  cover(exec_now && exec_pend && !en); cover(refetch);
  cover(tx_full); cover(rx_full);
 end
end
genvar f_op;
generate for(f_op=0;f_op<8;f_op=f_op+1) begin: f_opcode_cover
 always @(posedge clk) if(f_valid) cover(exec_now && complete && opc==f_op);
end endgenerate

`endif
endmodule
`default_nettype wire

