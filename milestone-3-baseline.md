# Milestone 3 — Single-cycle starting point

## Purpose

Before adding pipeline stages, the CPU had to be understood as a complete datapath: fetch an instruction using the PC, decode it, read register operands, compute the result, access memory if necessary, and write the destination register. In the supplied Milestone 3 snapshot, those operations are connected in a single-cycle design.

## Architecture in this version

- `rv32i_cpu.v`: controller (`maindec`, `aludec`) and datapath.
- `basic_modules.v`: register file, ALU, adder and mux.
- `RV32I_System.v`: CPU connected to memory, address decoding, GPIO and timer through the board-level system.
- `RV32I_System_tb.v`: system-level clock and reset stimulus.

The CPU's external ports carry the program counter, fetched instruction, memory address, memory read/write data and write enable. Keeping these ports stable makes it possible to change the CPU internally without changing the surrounding FPGA system.

The saved baseline has direct ALU-to-memory addressing, a direct register-file result selection and next-PC logic for BEQ, BLT, BGEU, JAL and JALR. The decoder also includes common arithmetic/logical operations and word-access paths. It has no IF/ID, ID/EX, EX/MEM or MEM/WB storage yet; there is no inter-instruction forwarding or stall logic.

## What this establishes for the next stage

The single-cycle implementation gives a reference for where each value and control signal originally comes from. Once execution is split across cycles, the instruction, PC, operand values, destination register and control bits must stay aligned. Simply adding registers around the ALU would not preserve that relationship.

The saved Milestone 3 CPU is 364 lines, and its basic modules are 305 lines. No student-marked additions are present in these two files in this particular snapshot, so it is documented as the baseline rather than claiming that the supplied starter was implemented from scratch.
