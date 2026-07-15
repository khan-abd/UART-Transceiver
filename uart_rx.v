`timescale 1ns / 1ps

module uart_rx #(
    parameter CLKS_PER_BIT = 5208
)(
    input        clk,
    input        reset,
    input        rx_serial,
    output reg   rx_done,
    output reg [7:0] rx_byte
);

    parameter IDLE  = 3'b000;
    parameter START = 3'b001;
    parameter DATA  = 3'b010;
    parameter STOP  = 3'b011;
    parameter CLEAN = 3'b100;
    
    reg [2:0] state;
    reg [12:0] clk_count;
    reg [2:0] bit_idx;
    
    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            rx_done <= 1'b0;
            rx_byte <= 8'h00;
            clk_count <= 0;
            bit_idx <= 0;
        end else begin
            case (state)
                IDLE: begin
                    rx_done <= 1'b0;
                    clk_count <= 0;
                    bit_idx <= 0;
                    if (rx_serial == 1'b0) begin // Start bit detected
                        state <= START;
                    end
                end
                
                START: begin
                    if (clk_count == (CLKS_PER_BIT-1)/2) begin // Middle of start bit
                        if (rx_serial == 1'b0) begin
                            clk_count <= 0;
                            state <= DATA;
                        end else begin
                            state <= IDLE; // False alarm
                        end
                    end else begin
                        clk_count <= clk_count + 1;
                    end
                end
                
                DATA: begin
                    if (clk_count < CLKS_PER_BIT-1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        clk_count <= 0;
                        rx_byte[bit_idx] <= rx_serial; // Sample bit
                        
                        if (bit_idx < 7) begin
                            bit_idx <= bit_idx + 1;
                        end else begin
                            bit_idx <= 0;
                            state <= STOP;
                        end
                    end
                end
                
                STOP: begin
                    if (clk_count < CLKS_PER_BIT-1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        clk_count <= 0;
                        rx_done <= 1'b1;
                        state <= CLEAN;
                    end
                end
                
                CLEAN: begin
                    rx_done <= 1'b0;
                    state <= IDLE;
                end
                
                default: state <= IDLE;
            endcase
        end
    end
endmodule
