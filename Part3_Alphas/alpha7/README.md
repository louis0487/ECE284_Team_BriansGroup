# alpha7 — Tiling for larger layers

- **Idea**: run layers larger than the 8×8 array on the same RTL by tiling in software. `features[24]` (256→8) uses input-channel tiling (the SFU adds the partial result of the previous tile from pmem; ReLU after the last tile); `features[30]` (8→512) uses output-channel tiling (only the weights change per tile).
- **Type**: both.
- **Files**:
  - `software/gen_layer.py`: extracts the 4-bit weights and activations of a layer from the trained model, tiles them and writes the stimulus and golden files.
  - `hardware/verilog`: Part 1 RTL and the parameterized `core_tb_tile.v`.
  - `hardware/sim`: `features[24]`, 32 input tiles × 9 kernel positions.
  - `hardware/sim_InputCh8OutputCh512`: `features[30]`, 64 output tiles × 9 kernel positions.
- **How to run**: `cd hardware/sim` (or `cd hardware/sim_InputCh8OutputCh512`), `iveri filelist`, `irun`.
- **Result**: both layers match their golden outputs (65,645 and 139,213 cycles); psums stay far below the 16-bit limit.
