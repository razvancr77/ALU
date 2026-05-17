# ALU
8-bit Verilog ALU with hardware-level implementation of Robertson multiplication and Restoring division , addition and subtraction
Overview
This repository contains the RTL (Register-Transfer Level) implementation of an 8-bit Arithmetic Logic Unit (ALU) written in Verilog. The project features a hybrid architecture combining pure combinational logic for basic arithmetic/bitwise operations with complex sequential Finite State Machines (FSMs) for multiplication and division algorithms.

# Key Features
Data Width: 8-bit inputs (a, b) and 8-bit main output (result).

Status Flags: Hardware calculation for ZERO, NEG (Negative), and OVFL (Overflow).

Combinational Operations: Addition, Subtraction, Bitwise AND/OR/XOR, and Logical Left/Right Shift.

Sequential Multiplication: Implements Robertson's Algorithm for signed integers (2's complement).

Sequential Division: Implements the Restoring Division Algorithm.

Advanced Datapath: Supports processing a 16-bit dividend and an 8-bit divisor through an 8-bit shared bus. The top-level FSM multiplexes the data over 3 distinct clock cycles.

Multi-Cycle Output: Outputs the 8-bit Quotient followed by the 8-bit Remainder in consecutive clock cycles.

Exception Handling: Includes a dedicated div_by_zero flag.

# Architecture & Design
The system is designed with a strong separation between the Datapath and the Control Unit:

Top-Level ALU (ALU.v): Acts as the main wrapper. It decodes a 4-bit opcode and uses a central FSM to manage a shared internal bus (inbus_comun). It routes the correct inputs to the sequential modules and multiplexes the final output.

Sub-Modules: * The sequential modules (robertson_multiplier and restoring_division) are completely decoupled, featuring their own localized control units (control_unit / control_unit_div) that generate control signals for the internal registers and parallel adders.

Synchronization: Execution is managed via Start and Stop handshaking signals to coordinate the main ALU FSM with the sub-module FSMs.

# Simulation & Testing
The project includes comprehensive testbenches developed and verified in ModelSim.

ALU_tb.v: Top-level testbench validating all opcode selections, flag generation, and FSM bus-routing (including the 3-cycle 16-bit division data load).

inmultitor_tb.v: Isolated testing for the Robertson multiplier logic.

impartitor_tb.v: Isolated testing for the restoring division logic.
