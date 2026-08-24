module uart_rx (
    input clk,
    input reset,
    input rx_line,
    output reg [7:0] rx_data,
    output reg rx_done,
    output reg parity_err,
    output reg frame_err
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

// simple 2-FF synchronizer for the incoming line
reg rx_ff1, rx_sync;
always @(posedge clk) begin
    if (reset) begin
        rx_ff1 <= 1'b1;
        rx_sync <= 1'b1;
    end
    else begin
        rx_ff1 <= rx_line;
        rx_sync <= rx_ff1;
    end
end

always @(posedge clk) begin
    if (reset) begin
        state <= IDLE;
        clk_count <= 0;
        bit_index <= 0;
        rx_done <= 1'b0;
        parity_err <= 1'b0;
        frame_err <= 1'b0;
    end
    else begin
        rx_done <= 1'b0;   

        case (state)

            IDLE: begin
                clk_count <= 0;
                if (rx_sync == 1'b0)      
                    state <= START;
            end

            START: begin
                
                if (clk_count == (CLKS_PER_BIT/2 - 1)) begin
                    clk_count <= 0;
                    if (rx_sync == 1'b0) begin
                        bit_index <= 0;
                        state <= DATA;
                    end
                    else
                        state <= IDLE;   
                end
                else
                    clk_count <= clk_count + 1'b1;
            end

            DATA: begin
                
                if (clk_count == CLKS_PER_BIT-1) begin
                    clk_count <= 0;
                    data_reg[bit_index] <= rx_sync;
                    if (bit_index == 3'd7)
                        state <= PARITY;
                    else
                        bit_index <= bit_index + 1'b1;
                end
                else
                    clk_count <= clk_count + 1'b1;
            end

            PARITY: begin
                if (clk_count == CLKS_PER_BIT-1) begin
                    clk_count <= 0;
                    parity_err <= (rx_sync != ^data_reg);   
                    state <= STOP;
                end
                else
                    clk_count <= clk_count + 1'b1;
            end

            STOP: begin
                if (clk_count == CLKS_PER_BIT-1) begin
                    clk_count <= 0;
                    frame_err <= (rx_sync != 1'b1);
                    rx_data <= data_reg;
                    rx_done <= 1'b1;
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
