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
