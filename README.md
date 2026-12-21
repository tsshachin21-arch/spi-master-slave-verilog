# SPI Master-Slave in Verilog

Parameterized, synthesizable SPI master and slave RTL in Verilog,
verified with a self-checking testbench.

## Features
- SPI Mode 0 (CPOL = 0, CPHA = 0)
- MSB-first, full-duplex transfer over SCLK, CS_n, MOSI, MISO
- 4-state FSM master: IDLE, LOAD, TRANSFER, COMPLETE
- Configurable data width and clock divider
- Busy/done handshaking
- Edge-detection based slave synchronized to system clock

## Files
- spi_master.v : SPI master RTL
- spi_slave.v  : SPI slave RTL
- spi_tb.v     : Self-checking testbench, 8 directed tests

## How it works
Data is sampled on the rising edge of SCLK and shifted on the
falling edge. CS_n frames the transfer: it goes low before the
first bit and high after the last bit. Master and slave exchange
one byte simultaneously in opposite directions.

## Verification
8 directed tests covering alternating patterns (55, AA, A5),
all-zeros, all-ones, and random data. The testbench compares
expected vs actual for both directions and prints PASS/FAIL.

## Tools
Verilog, EDA Playground (Icarus Verilog), Xilinx Vivado
