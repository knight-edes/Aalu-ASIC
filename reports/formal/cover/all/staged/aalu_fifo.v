`default_nettype none
module aalu_fifo #(parameter DATA_WIDTH=16, DEPTH=4, LEVEL_WIDTH=$clog2(DEPTH+1)) (
    input wire clk, rst, flush, push, pop,
    input wire [DATA_WIDTH-1:0] wdata,
    output wire [DATA_WIDTH-1:0] rdata,
    output wire empty, full,
    output reg [LEVEL_WIDTH-1:0] level
);
    localparam PTR_WIDTH = DEPTH > 1 ? $clog2(DEPTH) : 1;
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    reg [PTR_WIDTH-1:0] rd, wr;
    wire push_fire = push && !full;
    wire pop_fire = pop && !empty;
    assign empty = level == 0;
    assign full = level == DEPTH;
    assign rdata = empty ? {DATA_WIDTH{1'b0}} : mem[rd];
    function automatic [PTR_WIDTH-1:0] next_ptr(input [PTR_WIDTH-1:0] ptr);
        next_ptr = (ptr == DEPTH-1) ? 0 : ptr + 1'b1;
    endfunction
    always @(posedge clk) begin
        if (rst || flush) begin rd <= 0; wr <= 0; level <= 0; end
        else begin
            if (push_fire) begin mem[wr] <= wdata; wr <= next_ptr(wr); end
            if (pop_fire) rd <= next_ptr(rd);
            case ({push_fire,pop_fire})
                2'b10: level <= level + 1'b1;
                2'b01: level <= level - 1'b1;
                default: ;
            endcase
        end
    end

`ifdef FORMAL
reg f_valid = 0;
reg [DATA_WIDTH-1:0] f_queue [0:DEPTH-1];
integer f_i;
always @(posedge clk) begin
 f_valid <= 1;
 if (!f_valid) assume(rst);
 if (f_valid) begin
  assert(level <= DEPTH);
  assert(rd < DEPTH && wr < DEPTH);
  if (empty) assert(rdata == 0);
  else assert(rdata == f_queue[0]);
  if ($past(rst || flush)) assert(level == 0);
  else case ({$past(push && !full),$past(pop && !empty)})
   2'b10: assert(level == $past(level)+1);
   2'b01: assert(level == $past(level)-1);
   default: assert(level == $past(level));
  endcase
  cover(full); cover(empty && $past(full));
  cover(push && pop && !full && !empty && !rst && !flush);
 end
 if (!rst && !flush) begin
  if (pop && !empty) for (f_i=0; f_i<DEPTH-1; f_i=f_i+1) f_queue[f_i] <= f_queue[f_i+1];
  if (push && !full) f_queue[level-(pop && !empty)] <= wdata;
 end
end

`endif
endmodule
`default_nettype wire
