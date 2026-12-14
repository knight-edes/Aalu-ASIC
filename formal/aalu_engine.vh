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
