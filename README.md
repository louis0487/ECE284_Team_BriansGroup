# ECE 284 Final Project — Team BriansGroup (Brian's Group)

4-bit VGG16 on an 8×8 weight-stationary systolic array, with differential video-frame processing, mapped to a Cyclone IV GX FPGA.

Members: Yu-Chi Wang, Pei-Yu Liu, Louis Lin, Yi-Hua Lin, Bing-You Yu

## Layout

| Folder | Content |
|---|---|
| `Part1_Vanilla/software` | VGG16 4-bit QAT notebook (+ PDF), 91.67 % test accuracy, squeezed 8→8 layer `features[27]` |
| `Part1_Vanilla/hardware` | RTL core (`core.v` → `corelet.v`), `core_tb.v`, `sim/` (filelist and stimulus / golden files) |
| `Part2_Diff_Processing` | Differential processing of four 8-bit frames (`verilog/`, `sim/` with the Python generator) |
| `Part3_Alphas/alpha1..alpha7` | +alpha designs, each with its own README |
| `Part4_docs` | Report, poster, progress report, FPGA report (+ the Quartus project of the baseline corelet) |

## How to run

Every hardware folder is self-contained and runs from its `sim/` folder:

```
cd Part1_Vanilla/hardware/sim
iveri filelist
irun
```

(equivalently `iverilog -c filelist -o a.out && vvp a.out`)

## Simulation results (Icarus Verilog)

| Design | Result | Cycles |
|---|---|---|
| Part 1 baseline | all psums, accumulated and ReLU outputs matched | 2,188 |
| Part 2 conventional / differential | 1024 / 1024 output pixels matched, both methods | 113,192 / 74,186 |
| Alpha 1 zero-activation gating | matched | 2,188 |
| Alpha 2 MAC pipelining | matched | 2,188 |
| Alpha 3 reset-free kernel switching | matched | 2,080 |
| Alpha 4 block-RAM FIFOs | matched | 2,197 |
| Alpha 5 OFIFO read/write overlap | matched | 1,837 |
| Alpha 7 tiling: features[24] / features[30] | matched | 65,645 / 139,213 |

Alpha 6 (cosine-annealing learning rate) is software only.

## Added after the poster session (Dec 3)

- Alpha 3 (reset-free kernel switching) was "in progress" on the poster; its RTL, simulation and FPGA results were completed afterwards.
- The Alpha 4 memory verification (`Part3_Alphas/alpha4/hardware/verification`) was done afterwards.

Both are described in the report (`Part4_docs/ECE284_Team_BriansGroup_Report.pdf`).
