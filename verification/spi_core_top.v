module spi_core_top #(parameter NUM_ENGINES=2)(
 input clk,rst,spi_cs_n,spi_sclk,spi_mosi,
 output spi_miso,spi_miso_oe,
 input [31:0] gpio_in, output [31:0] gpio_out,gpio_oe
);
 wire host_wr_en,host_rd_en,host_ready,host_error;
 wire [7:0] host_addr;
 wire [15:0] host_wdata,host_rdata;
 aalu_spi spi(.*);
 aalu_core #(.NUM_ENGINES(NUM_ENGINES)) core(.*);
endmodule
