reg f_valid=0;
reg f_seen;
always @(posedge clk) begin
 f_valid<=1;
 if (!f_valid) assume(rst);
 if (f_valid) begin
   assert(!(host_rd_en && host_wr_en));
   assert(count<=40);
   if (host_rd_en) assert(command==2 && count==16 && host_ready && selected);
   if (host_wr_en) assert(command==1 && count==32 && host_ready && selected);
   if (rst || cs2 || !armed || !host_ready) assert(!host_rd_en && !host_wr_en);
   if (rst || spi_cs_n) assert(!spi_miso_oe);
   if ($past(rst)) begin assert(count==0); assert(!pending_read && !pending_write); end
   if (!$past(rst) && $past(selected && count==40)) assert(count==40);
   if (!$past(rst) && $past(selected && pending_read)) begin
     assert(response==($past(host_ready && !host_error) ? $past(host_rdata) : 16'h0000));
   end
   if (!$past(rst) && $past(selected && (pending_read || pending_write))) begin
     assert(status==(!$past(host_ready) ? 8'h03 : $past(host_error) ? 8'h01 : 8'h00));
   end
   if (host_rd_en || host_wr_en) assert(!f_seen);
   cover(host_rd_en); cover(host_wr_en);
   cover(selected && count==40 && command==2);
   cover(selected && count==40 && command==1);
   cover(selected && count==40 && status==2);
   cover(selected && count==40 && status==3);
 end
 if (rst || !selected) f_seen<=0;
 else if (host_rd_en || host_wr_en) f_seen<=1;
end
// Serial datapath recurrence, including the final incoming bit.
always @(posedge clk) if (f_valid && !$past(rst)) begin
 if ($past(selected && rise && count<40)) begin
   assert(rx_shift=={$past(rx_shift[14:0]),$past(mo2)});
   if ($past(count)==7) assert(command=={$past(rx_shift[6:0]),$past(mo2)});
   if ($past(count)==15) assert(host_addr=={$past(rx_shift[6:0]),$past(mo2)});
   if ($past(count)==31 && $past(command)==1)
     assert(host_wdata=={$past(rx_shift[14:0]),$past(mo2)});
 end
 if ($past(selected && fall)) begin
   if ($past(count)>=16 && $past(count)<32 && $past(command)==2)
     assert(miso==(($past(response) >> (31-$past(count))) & 1));
   else if ($past(count)>=32 && $past(count)<40)
     assert(miso==(($past(status) >> (39-$past(count))) & 1));
   else assert(!miso);
 end
end
