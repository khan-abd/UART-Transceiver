# UART Transceiver Design & Verification

A full-duplex Universal Asynchronous Receiver-Transmitter (UART) designed in Verilog for asynchronous serial hardware communication. 

## Overview
This project contains the design and verification of a standard UART protocol which allows two hardware devices to communicate serially without a shared clock line.

The system is split into three main modules:
1. **Transmitter (`uart_tx.v`)**: Contains a Baud Rate Generator and a Parallel-in-Serial-out (PISO) shift register to convert an 8-bit parallel data byte into a serial bitstream.
2. **Receiver (`uart_rx.v`)**: Uses oversampling to detect the start bit, accurately sample the serial data in the middle of each bit period, and reconstruct the 8-bit byte.
3. **Testbench (`uart_tb.v`)**: A self-checking simulation environment that wires the transmitter directly into the receiver (loopback) to verify data integrity.

## Simulation
To run the simulation, you can use any standard Verilog simulator (such as ModelSim, Icarus Verilog, or Vivado).

Example using Icarus Verilog:
```bash
iverilog -o uart_sim uart_tx.v uart_rx.v uart_tb.v
vvp uart_sim
```

**Expected Output:**
```
SUCCESS: Sent 0xAB, Received 0xAB
```
