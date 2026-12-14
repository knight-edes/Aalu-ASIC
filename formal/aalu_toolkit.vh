reg f_valid = 0;
integer f_j;
reg [DATA_WIDTH-1:0] f_crc;
always @* begin
 f_crc = 0;
 for (f_j=0; f_j<DATA_WIDTH; f_j=f_j+1)
  if (f_j <= crc_len_m1) f_crc[f_j] = (f_j==0 ? 1'b0 : crc[f_j-1]) ^ ((crc[crc_len_m1]^data_bit) & crc_poly[f_j]);
end
always @(posedge clk) begin
 f_valid <= 1;
 if (!f_valid) assume(rst);
 assert(crc_next_bit == f_crc);
 if (f_valid) begin
  if ($past(rst)) begin assert(crc == $past(crc_init & crc_mask)); assert(!crc_en && !stuff_en && !line_en && run==0 && last_bit && !stuff_err && line_st); end
  if (!line_en || line_mode==0 || line_mode==3) begin assert(decoded_bit==raw_bit); assert(encoded_bit==encode_bit); end
  if (line_en && line_mode==1) assert((encoded_bit==line_st)==encode_bit);
  if (line_en && line_mode==2) assert((encoded_bit!=line_st)==encode_bit);
  assert(stuff_slot == (stuff_en && run == (stuff_limit==0 ? 8 : stuff_limit)));
  cover(stuff_slot); cover(line_en && line_mode==1); cover(line_en && line_mode==2);
 end
end
