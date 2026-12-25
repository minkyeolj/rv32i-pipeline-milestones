# Milestone 6 — Integrated program validation

The final milestone shifts the emphasis from modifying RTL to exercising the integrated processor. The CPU source and basic modules are byte-for-byte identical to Milestone 5. The changes are in the memory initialization image and the system testbench.

## Saved validation assets

| Artifact | Milestone 4 | Milestone 5 | Milestone 6 |
| --- | ---: | ---: | ---: |
| CPU RTL lines | 516 | 548 | 548 |
| MIF word width | 32 | 32 | 32 |
| MIF declared depth (words) | 521 | 521 | 512 |
| Explicit nonzero words | 55 | 62 | 132 |
| Testbench stop delay (ns) | 100,000 | 100,000 | 200,000 |

The counts come from the saved memory images. A nonzero word is not necessarily an instruction: MIF files also contain data.

The Milestone 6 image contains more instruction-like words than earlier versions, including repeated loads and stores, conditional control flow and jump instructions. In particular, the static encodings include BNE, BGE, BLTU, JAL and JALR. The longer simulation interval gives a more involved program additional time to run.

## What to inspect during simulation

The following are useful checks for the saved design. These are expected behaviors to verify, not new simulation results.

| Case | Signal or result to inspect |
| --- | --- |
| Arithmetic RAW dependency | `forward1_E` / `forward2_E` select the newest matching result |
| Immediate load-use dependency | PC and IF/ID hold for one cycle, with zero side-effect controls entering EX |
| Dependent store | `store_data_M` carries the forwarded register value |
| Taken branch or jump | PC selects `PCTargetE`; `FlushD` and `FlushE` clear younger instructions |
| Not-taken branch | Sequential instructions are preserved |
| JAL/JALR | Link value is the control-transfer instruction's PC + 4 |
| Register x0 | Writes and forwarding from x0 are suppressed |

The original system-level testbench uses a 1 ns time unit and a 20 ns input clock period. Its final stop delay was changed from 100,000 ns to 200,000 ns. The board design uses separate phase-shifted clocks for the dual-port memory and CPU, so the input clock alone does not establish a measured CPU performance figure.

The full course framework and initialization images are deliberately excluded from the public portfolio. Reproducing the system simulation requires the corresponding authorized course workspace, Altera/Quartus memory and PLL simulation libraries, and the saved program images. No new waveform, FPGA timing report or pass/fail score was generated for this repository.

Source: [testbench change](milestone-6-testbench-change.vh).
