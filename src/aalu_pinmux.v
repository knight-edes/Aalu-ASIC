`default_nettype none
module aalu_pinmux #(parameter NUM_ENGINES = 2) (
    input wire clk, rst,
    input wire [5*NUM_ENGINES-1:0] win_base,
    input wire [8*NUM_ENGINES-1:0] engine_out, engine_oe,
    input wire [31:0] gpio_in,
    output wire [31:0] gpio_sync,
    output wire [8*NUM_ENGINES-1:0] engine_in,
    output reg [31:0] gpio_out, gpio_oe, contention
);
    (* ASYNC_REG = "TRUE" *) reg [31:0] sync1, sync2;
    always @(posedge clk) begin
        if (rst) begin sync1 <= 0; sync2 <= 0; end
        else begin sync1 <= gpio_in; sync2 <= sync1; end
    end
    assign gpio_sync = sync2;
    wire [31:0] mapped_out [0:NUM_ENGINES-1];
    wire [31:0] mapped_oe [0:NUM_ENGINES-1];
    genvar e;
    generate for (e=0; e<NUM_ENGINES; e=e+1) begin : windows
        wire [4:0] base = win_base[5*e +: 5];
        wire [5:0] reverse = 6'd32 - {1'b0,base};
        wire [31:0] data = {24'b0,engine_out[8*e +: 8]};
        wire [31:0] oe = {24'b0,engine_oe[8*e +: 8]};
        wire [31:0] rotated_in = (sync2 >> base) | (sync2 << reverse);
        assign engine_in[8*e +: 8] = rotated_in[7:0];
        assign mapped_out[e] = (data << base) | (data >> reverse);
        assign mapped_oe[e] = (oe << base) | (oe >> reverse);
    end endgenerate
    integer i;
    always @* begin
        gpio_out = 0; gpio_oe = 0; contention = 0;
        if (!rst) begin
            for (i=NUM_ENGINES-1; i>=0; i=i-1) begin
                contention = contention | (gpio_oe & mapped_oe[i]);
                gpio_out = (gpio_out & ~mapped_oe[i]) | (mapped_out[i] & mapped_oe[i]);
                gpio_oe = gpio_oe | mapped_oe[i];
            end
        end
    end
endmodule
`default_nettype wire
