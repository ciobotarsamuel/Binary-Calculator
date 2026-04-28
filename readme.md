# Binary Calculator
![Status Completed](https://img.shields.io/badge/status-completed-brightgreen)

## Description
A digital binary calculator implemented in Verilog that performs arithmetic and logic operations on 8-bit inputs.  
The system includes an ALU, memory module, serial transmitter, frequency divider, and an FSM-based controller for coordinating data processing and communication.

## How to test
If you don't have a verilog compiler on your work station use EDA Playground : https://edaplayground.com/


## Features
- 8-bit Arithmetic Logic Unit (ALU)
  - Addition, subtraction, multiplication, division  
  - Bitwise operations (AND, OR, XOR, NAND, XNOR)  
  - Shift operations (left/right)  
  - Comparison operations  

- Flag generation (carry, borrow, overflow indicators)

- Data packaging into 32-bit frames

- Memory module
  - Read/Write support  
  - Parameterizable size  

- Serial data transmission
  - Bit-by-bit transfer  
  - Configurable transmission clock  

- Frequency divider
  - Adjustable clock for transmission control  

- FSM Controller
  - Manages memory access, data sampling, and transmission  
  - Handles system states and control signals  

## Architecture
The system processes input data through the ALU, optionally stores it in memory, and transmits it serially.  
All operations are coordinated by a finite state machine (FSM).

## Technologies
- Verilog HDL  
- Digital System Design  
- FSM (Finite State Machine)  
- Simulation tools (e.g., GTKWave)

## Status
✔ Completed and tested in simulation