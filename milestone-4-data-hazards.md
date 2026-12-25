# Milestone 4 — Five-stage pipeline and data hazards

Compared with Milestone 3, `rv32i_cpu.v` grew from 364 to 516 lines and `basic_modules.v` from 305 to 308. The external CPU interface and FPGA system were retained.

## 1. Move data and control into the correct stages

| Boundary | What is carried forward | Why |
| --- | --- | --- |
| IF/ID | `pc_D`, `inst_D` | Decode the instruction that was actually fetched |
| ID/EX | PC, instruction, operands, 14 control bits | Compute using operands and controls from the same instruction |
| EX/MEM | ALU address, result, store data, destination, memory and write controls | Access memory or preserve a non-load result |
| MEM/WB | selected result, destination and register-write enable | Write the result to the correct register |

The controller now decodes `inst_D`, rather than the current fetch instruction. ALU inputs and immediate fields come from the EX-stage values. Memory write enable, address and store data come from MEM; register write enable and destination come from WB. This is necessary because several different instructions can be active at once.

## 2. Forward the latest value

The key predicates in the saved implementation are `write_W` and `forward_M`. They reject register x0 as a destination, and MEM forwarding is enabled only for a register-writing non-load instruction.

The EX operand selection checks MEM first, then WB, then the operands captured by ID/EX. MEM has priority because it contains the newer result if both stages write the same destination. The writeback bypass into decode also handles a register read overlapping with a writeback. For store instructions the store payload is forwarded independently of the immediate used for the address.

This avoids inserting a stall between adjacent arithmetic instructions in the ordinary RAW dependency case.

## 3. Detect a load-use hazard

A load in EX cannot provide its memory result to the instruction immediately behind it. The design checks the destination against the **actual source registers used** by the decoded opcode.

- R-type, store and branch instructions use both source registers.
- Immediate arithmetic, loads and JALR use rs1.
- The test excludes rd = x0.

On a match, `stall_D` disables `PCWrite` and `IFIDWrite`. The instruction in decode is retained while `control_to_E` becomes zero, creating a bubble with no register write or memory write. After the load advances, its result can reach the consumer through WB forwarding.

```text
                1   2   3   4   5   6   7
lw  x5, 0(x1)  IF  ID  EX  MEM WB
add x6, x5,x2      IF  ID  ID  EX  MEM WB
                          ^ one bubble in EX
```

This is the intended schedule; it is not a captured waveform.

## 4. Extend the ALU

SLLI was added in two places: the instruction decoder selects control code `00100` for funct3 = 001 and funct7 = 0000000, and the ALU uses the lower five bits of its second operand as the shift amount. Both changes are required for a working immediate shift.

## Remaining limitation

The saved Milestone 4 PC logic handles JAL in decode, but it does not yet redirect on EX-stage conditional branches or JALR. That became the next milestone.

Source: [pipeline changes](milestone-4-pipeline.vh) and [ALU change](milestone-4-alu-extension.vh).
