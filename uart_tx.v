module uart_tx (
    input clk,
    input reset,
    input send,
    input [7:0] data_in,
    output reg tx_line,
    output reg busy
);

parameter CLKS_PER_BIT = 8;  

parameter IDLE   = 3'd0;
parameter START  = 3'd1;
parameter DATA   = 3'd2;
parameter PARITY = 3'd3;
parameter STOP   = 3'd4;

reg [2:0] state;
reg [15:0] clk_count;
reg [2:0] bit_index;
reg [7:0] data_reg;
reg parity_reg;

always @(posedge clk) begin
    if (reset) begin
        state <= IDLE;
        tx_line <= 1'b1;
        busy <= 1'b0;
        clk_count <= 0;
        bit_index <= 0;
    end
    else begin
        case (state)

            IDLE: begin
                tx_line <= 1'b1;     // line idle high
                busy <= 1'b0;
                clk_count <= 0;
                bit_index <= 0;
                if (send) begin
                    data_reg <= data_in;
                    parity_reg <= ^data_in;   // even parity over the 8 data bits
                    busy <= 1'b1;
                    state <= START;
                end
            end

            START: begin
                tx_line <= 1'b0;     // start bit
                if (clk_count == CLKS_PER_BIT-1) begin
                    clk_count <= 0;
                    state <= DATA;
                end
                else
                    clk_count <= clk_count + 1'b1;
            end

            DATA: begin
                tx_line <= data_reg[bit_index];   // LSB first
                if (clk_count == CLKS_PER_BIT-1) begin
                    clk_count <= 0;
                    if (bit_index == 3'd7) begin
                        bit_index <= 0;
                        state <= PARITY;
                    end
                    else
                        bit_index <= bit_index + 1'b1;
                end
                else
                    clk_count <= clk_count + 1'b1;
            end

            PARITY: begin
                tx_line <= parity_reg;
                if (clk_count == CLKS_PER_BIT-1) begin
                    clk_count <= 0;
                    state <= STOP;
                end
                else
                    clk_count <= clk_count + 1'b1;
            end

            STOP: begin
                tx_line <= 1'b1;     // stop bit
                if (clk_count == CLKS_PER_BIT-1) begin
                    clk_count <= 0;
                    busy <= 1'b0;
                    state <= IDLE;
                end
                else
                    clk_count <= clk_count + 1'b1;
            end

            default: state <= IDLE;

        endcase
    end
end

endmodule
