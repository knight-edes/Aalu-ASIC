`default_nettype none
module aalu_toolkit #(parameter DATA_WIDTH=16) (
    input wire clk, rst,
    input wire [DATA_WIDTH-1:0] crc_init, crc_poly,
    input wire [3:0] crc_len_m1,
    input wire crc_align,
    input wire [1:0] line_mode,
    input wire [2:0] stuff_limit,
    input wire stuff_mode, stuff_pol, raw_bit, data_bit, encode_bit,
    input wire [DATA_WIDTH-1:0] crc_n,
    input wire crc_en_n, stuff_en_n, line_en_n,
    input wire [3:0] run_n,
    input wire last_n, err_n, line_n,
    output reg [DATA_WIDTH-1:0] crc,
    output reg crc_en, stuff_en, line_en,
    output reg [3:0] run,
    output reg last_bit, stuff_err, line_st,
    output wire [DATA_WIDTH-1:0] crc_mask, crc_read, crc_next_bit,
    output wire [3:0] stuff_lim, data_run,
    output wire stuff_slot, decoded_bit, encoded_bit, stuff_bit
);
    localparam [1:0] LINE_NRZI=1, LINE_NRZI_1=2;
    wire [4:0] crc_len = {1'b0,crc_len_m1} + 1'b1;
    assign crc_mask = {DATA_WIDTH{1'b1}} >> (DATA_WIDTH-crc_len);
    assign crc_read = crc_align ? crc << (DATA_WIDTH-crc_len) : crc;
    assign crc_next_bit = ((crc << 1) ^ ((crc[crc_len_m1] ^ data_bit) ? crc_poly : {DATA_WIDTH{1'b0}})) & crc_mask;
    assign stuff_lim = stuff_limit == 0 ? 4'd8 : {1'b0,stuff_limit};
    assign stuff_slot = stuff_en && run == stuff_lim;
    assign stuff_bit = stuff_mode ? ~last_bit : ~stuff_pol;
    assign data_run = stuff_mode ? (data_bit == last_bit ? run + 1'b1 : 4'd1) :
                                   (data_bit == stuff_pol ? run + 1'b1 : 4'd0);
    assign decoded_bit = !line_en ? raw_bit : line_mode == LINE_NRZI ? (raw_bit == line_st) :
                         line_mode == LINE_NRZI_1 ? (raw_bit != line_st) : raw_bit;
    assign encoded_bit = !line_en ? encode_bit : line_mode == LINE_NRZI ? (encode_bit ? line_st : ~line_st) :
                         line_mode == LINE_NRZI_1 ? (encode_bit ? ~line_st : line_st) : encode_bit;
    // Engine supplies next state only after instruction-specific stall checks.
    always @(posedge clk) begin
        if (rst) begin
            crc <= crc_init & crc_mask; crc_en <= 0; stuff_en <= 0; line_en <= 0;
            run <= 0; last_bit <= 1; stuff_err <= 0; line_st <= 1;
        end else begin
            crc <= crc_n; crc_en <= crc_en_n; stuff_en <= stuff_en_n; line_en <= line_en_n;
            run <= run_n; last_bit <= last_n; stuff_err <= err_n; line_st <= line_n;
        end
    end

`ifdef FORMAL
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

`endif
endmodule
`default_nettype wire
