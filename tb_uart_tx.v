module tb_uart_tx();

parameter CLKS_PER_BIT = 8;

reg t_clk;
reg t_reset;
reg t_send;
reg [7:0] t_data;
wire t_tx;
wire t_busy;

uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) uut (
    .clk(t_clk),
    .reset(t_reset),
    .send(t_send),
    .data_in(t_data),
    .tx_line(t_tx),
    .busy(t_busy)
);

always #5 t_clk = ~t_clk;

initial begin
    t_clk = 0;
    t_reset = 1;
    t_send = 0;
    t_data = 8'b0;
    #20;
    t_reset = 0;

    $monitor("Time=%0t tx_line=%b busy=%b", $time, t_tx, t_busy);

    t_data = 8'b1011_0010;
    t_send = 1;
    #10;
    t_send = 0;


    #1000;

    $finish;
end

endmodule
