`default_nettype none
module aalu_spi (
 input wire clk, rst,
 input wire spi_cs_n, spi_sclk, spi_mosi,
 output wire spi_miso, spi_miso_oe,
 output wire host_wr_en, host_rd_en,
 output reg [7:0] host_addr,
 output reg [15:0] host_wdata,
 input wire [15:0] host_rdata,
 input wire host_ready, host_error
);
 (* ASYNC_REG = "TRUE" *) reg cs1, cs2, ck1, ck2, mo1, mo2;
 reg ck_prev;
 reg armed;
 reg [5:0] count;
 reg [7:0] command;
 reg [15:0] rx_shift, response;
 reg [7:0] status;
 reg pending_read, pending_write, miso;
 wire rise = ck2 && !ck_prev;
 wire fall = !ck2 && ck_prev;
 wire selected = armed && !cs2 && !rst;
 assign host_rd_en = selected && pending_read && host_ready;
 assign host_wr_en = selected && pending_write && host_ready;
 assign spi_miso_oe = selected && !spi_cs_n;
 assign spi_miso = miso;
 always @(posedge clk) begin
   if (rst) begin
     cs1<=1; cs2<=1; ck1<=0; ck2<=0; mo1<=0; mo2<=0; ck_prev<=0;
   end else begin
     cs1<=spi_cs_n; cs2<=cs1; ck1<=spi_sclk; ck2<=ck1;
     mo1<=spi_mosi; mo2<=mo1; ck_prev<=ck2;
   end
 end
 // Require a real deselected interval after reset (pipeline must fill).
 reg [2:0] startup;
 always @(posedge clk) begin
   if (rst) startup<=0;
   else startup<={startup[1:0],1'b1};
 end
 always @(posedge clk) begin
   if (rst) begin
     armed<=0; count<=0; command<=0; rx_shift<=0; response<=0;
     status<=0; pending_read<=0; pending_write<=0; miso<=0;
     host_addr<=0; host_wdata<=0;
   end else if (cs2 || !armed) begin
     if (cs2 && startup[2]) armed<=1;
     count<=0; command<=0; rx_shift<=0; response<=0; status<=0;
     pending_read<=0; pending_write<=0; miso<=0;
   end else begin
     pending_read<=0; pending_write<=0;
     if (pending_read || pending_write) begin
       status<= !host_ready ? 8'h03 : host_error ? 8'h01 : 8'h00;
       if (pending_read) response<=host_ready && !host_error ? host_rdata : 16'h0000;
     end
     if (rise && count<40) begin
       count<=count+1'b1;
       rx_shift<={rx_shift[14:0],mo2};
       case (count)
         7: begin
           command<={rx_shift[6:0],mo2};
           if ({rx_shift[6:0],mo2}>8'h02) status<=8'h02;
         end
         15: begin
           host_addr<={rx_shift[6:0],mo2};
           if (command==8'h02) pending_read<=1;
         end
         31: if (command==8'h01) begin
           host_wdata<={rx_shift[14:0],mo2}; pending_write<=1;
         end
         default: begin end
       endcase
     end
     if (fall) begin
       if (count>=16 && count<32 && command==8'h02)
         miso<=response[31-count];
       else if (count>=32 && count<40) miso<=status[39-count];
       else miso<=0;
     end
   end
 end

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

endmodule
`default_nettype wire
