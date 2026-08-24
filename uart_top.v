module uart_top (
    input clk,
    input reset,
    input btn_send,
    output led_busy,
    output led_rx_toggle,
    output led_err,
    output [7:0] rx_data
);

parameter CLKS_PER_BIT = 8;   

localparam [7:0] TEST_BYTE = 8'b10011011;   
                                              


reg btn_ff1, btn_ff2, btn_ff3;
always @(posedge clk) begin
    if (reset) begin
        btn_ff1 <= 1'b0;
        btn_ff2 <= 1'b0;
        btn_ff3 <= 1'b0;
    end
    else begin
        btn_ff1 <= btn_send;
        btn_ff2 <= btn_ff1;
        btn_ff3 <= btn_ff2;
    end
end
wire send_pulse = btn_ff2 & ~btn_ff3;

wire tx_line;
wire busy;
wire rx_done;
wire parity_err;
wire frame_err;

uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) tx_inst (
    .clk(clk),
    .reset(reset),
    .send(send_pulse),
    .data_in(TEST_BYTE),
    .tx_line(tx_line),
    .busy(busy)
);


uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) rx_inst (
    .clk(clk),
    .reset(reset),
    .rx_line(tx_line),
    .rx_data(rx_data),
    .rx_done(rx_done),
    .parity_err(parity_err),
    .frame_err(frame_err)
);

assign led_busy = busy;


reg rx_toggle;
always @(posedge clk) begin
    if (reset)
        rx_toggle <= 1'b0;
    else if (rx_done)
        rx_toggle <= ~rx_toggle;
end
assign led_rx_toggle = rx_toggle;


reg err_latch;
always @(posedge clk) begin
    if (reset)
        err_latch <= 1'b0;
    else if (rx_done)
        err_latch <= parity_err | frame_err;
end
assign led_err = err_latch;

endmodule
