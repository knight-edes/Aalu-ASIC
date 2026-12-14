reg f_valid = 0;
always @(posedge clk) begin
 f_valid <= 1;
 if (!f_valid) assume(rst);
 assert(!tick || en);
 if (f_valid) begin
  if ($past(rst || div_restart)) assert(count == 0 && acc == 0);
  else if ($past(restart || !en)) begin assert(count == $past(count)); assert(acc == $past(acc)); end
  else if ($past(tick)) begin assert(count == 0); assert(acc == ($past(acc)+$past(div_frac)) % 256); end
  else begin assert(count == $past(count)+17'd1); assert(acc == $past(acc)); end
  if ($past(div_int)==1 && $past(div_frac)==0 && $past(rst || div_restart)) assert(tick == en);
  cover(tick && div_frac != 0); cover(!en && count != 0);
 end
end
