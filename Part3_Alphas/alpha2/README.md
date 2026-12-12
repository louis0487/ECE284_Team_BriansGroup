# alpha2 — MAC pipelining

- **Idea**: split the multiply-add path of the MAC with a register `product_q` after the multiplier (the incoming psum is delayed in `c_pipe_q`); `mac_row` / `mac_array` add delay registers to keep the rows aligned.
- **Type**: hardware.
- **Files**: `hardware/verilog` (changed `mac.v`, `mac_tile.v`, `mac_row.v`, `mac_array.v`), `hardware/sim`, `results/` (Quartus 20.1 PPA, figure).
- **How to run**: `cd hardware/sim`, `iveri filelist`, `irun`.
- **Result**: all outputs match. Fmax 111.26 → 121.29 MHz (+9.0 %), registers +12.7 %.
