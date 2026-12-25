# RV32I CPU: from Single-Cycle to Five-Stage Pipeline

Computer Architecture coursework, Korea University (2026).

The goal of this project was to take a single-cycle RISC-V CPU and turn it into a five-stage pipelined processor in Verilog, while learning how to preserve correct execution when instructions overlap. The milestones are kept separate because the pipeline itself was only the first part of the problem. Data dependencies and control flow each required their own changes.

Hardware target: DE10-Lite FPGA (Intel MAX 10). Tools: Verilog HDL, Quartus Prime Lite, RTL simulation and RV32I machine code.

## Development history

| Stage | Main objective | Key change |
| --- | --- | --- |
| [Milestone 3](milestone-3-baseline.md) | Understand the baseline | Single-cycle datapath, register file, ALU, memory interface and next-PC logic |
| [Milestone 4](milestone-4-data-hazards.md) | Overlap instructions safely | Five pipeline stages, result forwarding, load-use stalls, SLLI |
| [Milestone 5](milestone-5-control-hazards.md) | Handle branches and jumps | EX-stage target selection, six conditional branch types, IF/ID and ID/EX flushes |
| [Milestone 6](milestone-6-validation.md) | Exercise the integrated CPU | Larger program image, longer simulation; same CPU RTL as Milestone 5 |

## Pipeline architecture

```mermaid
flowchart LR
    IF["IF: PC / fetch"] --> D["IF/ID"]
    D --> ID["ID: decode / register read"]
    ID --> E["ID/EX"]
    E --> EX["EX: ALU / branch"]
    EX --> M["EX/MEM"]
    M --> MEM["MEM: data access"]
    MEM --> W["MEM/WB"]
    W --> WB["WB: register write"]
    M -. "non-load result" .-> EX
    W -. "writeback value" .-> EX
    W -. "read bypass" .-> ID
    EX -. "target / flush" .-> IF
```

### Why forwarding and stalling are both needed

Consider these three instructions:

```asm
add x5, x1, x2
add x6, x5, x3
sw  x6, 0(x4)
```

The second instruction needs x5 before the first has reached writeback. Forwarding the latest result into the EX stage avoids waiting for the register file. Store data also needs forwarding, separately from the ALU operand used to calculate its address.

A load is different:

```asm
lw  x5, 0(x1)
add x6, x5, x2
```

The data is not available at the end of EX. The hazard detector therefore holds the PC and IF/ID register for one cycle and inserts a bubble by clearing the ID/EX control signals. The dependent instruction can then consume the data through the writeback forwarding path.

For branches and jumps, Milestone 5 resolves the target in EX. A taken control transfer redirects the PC and discards the two younger instructions, while allowing older instructions to finish normally.

## Source excerpts

- [Pipeline registers and hazard logic](milestone-4-pipeline.vh)
- [SLLI ALU addition](milestone-4-alu-extension.vh)
- [Branch and jump handling changes](milestone-5-control-hazards.vh)
- [Final simulation-duration change](milestone-6-testbench-change.vh)

These files preserve the implementation blocks from the saved milestone versions, in their original order with source line ranges. They are excerpts, not standalone RTL modules. The design notes describe what changed relative to the preceding version, including changes that are not reproduced as full source.

## Scope and attribution

The original RV32I single-cycle hardware and course framework were provided by Prof. Taeweon Suh, Korea University (original file headers dated 2020 and 2025). The annotated implementation blocks in the supplied milestone files identify the student modifications. Full course starter code, generated Altera PLL and memory IP, and raw program images are not redistributed here.

This is a coursework implementation of the RV32I instructions exercised by the project, not a claim of complete ISA compliance. The milestone comparisons and memory-image summaries come from the archived files. No new FPGA timing measurements or simulation-pass claims are included.
