# Milestone 5 — Control hazards

Milestone 4 had the basic pipeline and data-hazard paths, but did not yet have a unified EX-stage next-PC decision. Milestone 5 changes the fetch and pipeline-register control logic to handle taken branches and jumps.

## 1. Resolve control transfers in EX

The branch unit uses the ALU subtraction flags. The signed comparisons use N XOR V, while unsigned comparisons use the carry flag.

| Instruction | Taken condition |
| --- | --- |
| BEQ | Z |
| BNE | not Z |
| BLT | N XOR V |
| BGE | not (N XOR V) |
| BLTU | not C |
| BGEU | C |

BEQ, BLT and BGEU were already represented in the earlier branch logic. BNE, BGE and BLTU were added here, so `BranchTakenE` combines all six conditions. `PCSrcE` is asserted for a taken branch, JAL or JALR. The target is selected from the corresponding EX-stage destination; JALR clears address bit 0.

The link value for JAL and JALR remains PC + 4 of the instruction in EX, and is passed through the later stages.

## 2. Flush only the younger instructions

When a branch is taken or a jump is resolved in EX, the instructions currently in IF and ID are from the old path. The branch itself and any older instructions must still finish.

The implementation asserts `FlushD` and `FlushE` together when `PCSrcE` is true:

- IF/ID is cleared before accepting another fetched instruction.
- ID/EX's instruction, operands, PC and control bits are cleared.
- EX/MEM and MEM/WB continue their normal progression.

Both register-write and memory-write controls become zero on the discarded path. That is important: clearing data alone does not prevent a wrong-path store or register write.

## 3. Set control priority

The updated PC register chooses reset first, then `PCTargetE` on a valid redirect, then PC + 4 if `PCWrite` allows it. The IF/ID update prioritizes reset and flush over its normal write enable. The ID/EX control selection treats both a data stall and a control flush as reasons to inject zero controls.

```text
                    cycle k                cycle k+1
IF                  wrong-path I2          fetch at target
ID                  wrong-path I1          bubble
EX                  taken branch / jump    bubble
MEM                 older instruction     branch / jump
WB                  older instruction     older instruction
```

This illustrates the intended pipeline state at a redirect, not a measured waveform.

## Program image

The saved memory image was also revised. It includes BNE, BEQ, JAL and JALR encodings in addition to the arithmetic and load/store instructions in the previous image. This makes it possible to exercise redirects rather than just sequential execution.

The CPU source is now 548 lines. The basic ALU module and system wrapper did not change from Milestone 4.

Source: [control hazard changes](milestone-5-control-hazards.vh).
