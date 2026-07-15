`timescale 1ns / 1ps

module uart_tb;

    reg clk;
    reg reset;
    
    // TX signals
    reg tx_start;
    reg [7:0] tx_data;
    wire tx_active;
    wire tx_serial;
    wire tx_done;
    
    // RX signals
    wire rx_done;
    wire [7:0] rx_byte;
    
    // Instantiate Transmitter
    uart_tx #(
        .CLKS_PER_BIT(10) // Small number for fast simulation
    ) tx_inst (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_active(tx_active),
        .tx_serial(tx_serial),
        .tx_done(tx_done)
    );
    
    // Instantiate Receiver (loopback tx_serial into rx_serial)
    uart_rx #(
        .CLKS_PER_BIT(10)
    ) rx_inst (
        .clk(clk),
        .reset(reset),
        .rx_serial(tx_serial), // LOOPBACK HERE
        .rx_done(rx_done),
        .rx_byte(rx_byte)
    );
    
    // Clock generation (50MHz)
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end
    
    // Test sequence
    initial begin
        // Init
        reset = 1;
        tx_start = 0;
        tx_data = 0;
        #100;
        reset = 0;
        #100;
        
        // Send a byte (0xAB)
        tx_data = 8'hAB;
        tx_start = 1;
        #20;
        tx_start = 0;
        
        // Wait for RX to finish
        wait(rx_done == 1'b1);
        #20;
        
        // Verification Assertion
        if (rx_byte == 8'hAB) begin
            $display("SUCCESS: Sent 0xAB, Received 0xAB");
        end else begin
            $display("ERROR: Sent 0xAB, Received 0x%h", rx_byte);
        end
        
        // End simulation
        #100;
        $finish;
    end

endmodule
