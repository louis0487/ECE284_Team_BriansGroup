# alpha1 — Zero-activation gating

- **Idea**: more than half of the activations entering `features[27]` are zero. A new register `a_m` holds the last non-zero activation so the multiplier inputs do not toggle, and a zero flag `z_q` forwards the incoming psum directly to `out_s`.
- **Type**: hardware.
- **Files**:
  - `hardware/`: final version (Alpha 1b, `mac_tile.v` / `mac.v` changed), `verilog/` + `sim/`.
  - `hardware_v0_zero_operands/`: first version, which forced the multiplier operands to zero (kept for comparison, runs the same way).
  - `results/`: Quartus 20.1 PPA (vectorless and activity-based power), testbench log, figure.
- **How to run**: `cd hardware/sim`, `iveri filelist`, `irun`.
- **Result**: all outputs match (2,188 cycles); multiplier toggles −46.8 % in RTL simulation. On the FPGA: 17,754 LE, Fmax 109.87 MHz, core dynamic power +3.2 % (activity-based) vs. the baseline: the 288 added registers cost more than the multiplier activity saved.
