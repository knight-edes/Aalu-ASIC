reg f_valid = 0;
always @(posedge clk) begin
 f_valid <= 1;
 if (!f_valid) assume(rst);
 if (f_valid) begin
  if ($past(rst)) assert(counter == 0 && stamp == 0 && !flag && !prev);
  else begin
   assert(prev == $past(pin));
   if ($past((mode==1 && pin && !prev)||(mode==2 && !pin && prev)||(mode==3 && pin!=prev))) begin
    assert(flag && stamp == $past(counter));
    if ($past(period_mode)) assert(counter == 1);
   end else begin
    assert(stamp == $past(stamp));
    assert(flag == ($past(flag) && !$past(read_stamp)));
   end
   if (!$past(hit && period_mode)) assert(counter == $past(counter)+1'b1);
  end
  cover(flag); cover(flag && read_stamp && hit);
 end
end
