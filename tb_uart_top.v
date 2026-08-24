module tb_uart_top();

parameter CLKS_PER_BIT = 8;

reg t_clk;
reg t_reset;
reg t_btn;
wire t_busy;
wire t_rxtoggle;
wire t_err;
wire [7:0] t_rxdata;

uart_top #(.CLKS_PER_BIT(CLKS_PER_BIT)) uut (
    .clk(t_clk),
    .reset(t_reset),
    .btn_send(t_btn),
    .led_busy(t_busy),
    .led_rx_toggle(t_rxtoggle),
    .led_err(t_err),
    .rx_data(t_rxdata)
);

always #5 t_clk = ~t_clk;

initial begin
    t_clk = 0;
    t_reset = 1;
    t_btn = 0;
    #20;
    t_reset = 0;

    $monitor("Time=%0t busy=%b rx_toggle=%b err=%b rx_data=%b", $time, t_busy, t_rxtoggle, t_err, t_rxdata);

    // press and release the send button, like a real button press
    #20;
    t_btn = 1;
    #20;
    t_btn = 0;

    // wait long enough for the whole frame to go TX -> loopback -> RX
    #1500;

    $finish;
end

endmodule
