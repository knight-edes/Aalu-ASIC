`default_nettype none
// Production top: two engines, fixed board pinout, no gated clocks.
module tt_um_aalu (
    input wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input wire ena, clk, rst_n
);
    wire run_request = ena & rst_n;
    // Catch deselection/reset even with the clock stopped. Release only
    // after two rising edges; the synchronous core sees reset on both.
    (* ASYNC_REG = "TRUE" *) reg [1:0] reset_pipe;
    always @(posedge clk or negedge run_request) begin
        if (!run_request) reset_pipe <= 2'b11;
        else reset_pipe <= {reset_pipe[0], 1'b0};
    end
    wire rst = !run_request | reset_pipe[1];
    wire io_enable = !rst;
    wire host_wr_en, host_rd_en, host_ready, host_error;
    wire [7:0] host_addr;
    wire [15:0] host_wdata, host_rdata;
    wire [31:0] gpio_in, gpio_out, gpio_oe;
    wire miso, miso_oe;
    wire [6:0] pin_out;

    aalu_spi u_spi (
        .clk(clk), .rst(rst), .spi_cs_n(ui_in[0]),
        .spi_sclk(ui_in[1]), .spi_mosi(ui_in[2]),
        .spi_miso(miso), .spi_miso_oe(miso_oe),
        .host_wr_en(host_wr_en), .host_rd_en(host_rd_en),
        .host_addr(host_addr), .host_wdata(host_wdata),
        .host_rdata(host_rdata), .host_ready(host_ready), .host_error(host_error)
    );
    aalu_core #(.NUM_ENGINES(2)) u_core (
        .clk(clk), .rst(rst), .host_wr_en(host_wr_en), .host_rd_en(host_rd_en),
        .host_addr(host_addr), .host_wdata(host_wdata), .host_rdata(host_rdata),
        .host_ready(host_ready), .host_error(host_error),
        .gpio_in(gpio_in), .gpio_out(gpio_out), .gpio_oe(gpio_oe)
    );
    aalu_pinmap u_pinmap (
        .io_enable(io_enable), .pin_in(ui_in[7:3]), .pin_io_in(uio_in),
        .pin_out(pin_out), .pin_io_out(uio_out), .pin_io_oe(uio_oe),
        .gpio_in(gpio_in), .gpio_out(gpio_out), .gpio_oe(gpio_oe)
    );
    // Dedicated MISO is not tristatable; use point-to-point SPI.
    assign uo_out = {pin_out, (io_enable & miso_oe & miso)};
endmodule
`default_nettype wire
