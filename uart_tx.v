`timescale 1ns / 1ps

module uart_tx #(
    parameter CLKS_PER_BIT = 5208 // e.g. 50MHz / 9600 baud
)(
    input       clk,
    input       reset,
    input       tx_start,
    input [7:0] tx_data,
    output reg  tx_active,
    output reg  tx_serial,
    output reg  tx_done
);

    parameter IDLE  = 3'b000;
    parameter START = 3'b001;
    parameter DATA  = 3'b010;
    parameter STOP  = 3'b011;
    parameter CLEAN = 3'b100;
    
    reg [2:0] state;
    reg [12:0] clk_count;
    reg [2:0] bit_idx;
    reg [7:0] data_reg;
    
    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            tx_serial <= 1'b1; // Idle state is high
            tx_active <= 1'b0;
            tx_done <= 1'b0;
            clk_count <= 0;
            bit_idx <= 0;
        end else begin
            case (state)
                IDLE: begin
                    tx_serial <= 1'b1;
                    tx_done <= 1'b0;
                    clk_count <= 0;
                    bit_idx <= 0;
                    if (tx_start) begin
                        tx_active <= 1'b1;
                        data_reg <= tx_data;
                        state <= START;
                    end else begin
                        tx_active <= 1'b0;
                    end
                end
                
                START: begin
                    tx_serial <= 1'b0; // Start bit is low
                    if (clk_count < CLKS_PER_BIT-1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        clk_count <= 0;
                        state <= DATA;
                    end
                end
                
                DATA: begin
                    tx_serial <= data_reg[bit_idx];
                    if (clk_count < CLKS_PER_BIT-1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        clk_count <= 0;
                        if (bit_idx < 7) begin
                            bit_idx <= bit_idx + 1;
                        end else begin
                            bit_idx <= 0;
                            state <= STOP;
                        end
                    end
                end
                
                STOP: begin
                    tx_serial <= 1'b1; // Stop bit is high
                    if (clk_count < CLKS_PER_BIT-1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        clk_count <= 0;
                        tx_done <= 1'b1;
                        tx_active <= 1'b0;
                        state <= CLEAN;
                    end
                end
                
                CLEAN: begin
                    tx_done <= 1'b0;
                    state <= IDLE;
                end
                
                default: state <= IDLE;
            endcase
        end
    end
endmodule
