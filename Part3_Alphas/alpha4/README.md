# alpha4 — Block-RAM FIFOs

- **Idea**: the FIFOs of L0 and the OFIFO take 10,240 of the 12,098 baseline registers. Each 64-entry lane is rewritten as `reg mem[0:63]` with a registered read, which Quartus maps to an M9K block RAM.
- **Type**: hardware.
- **Files**:
  - `hardware/verilog`, `hardware/sim`: the design (testbench issues load, execute and the pmem write one cycle later to match the RAM read latency).
  - `hardware/verification/` (added after the poster session): proof that every lane is a separate memory — Fitter RAM summary, fitted-netlist table, per-lane scoreboard on the real run, lane-tagged stress test, gate-level simulation of the fitted netlist and fault injection. See its README.
  - `software/extract_atoms.py`: helper for the gate-level simulation.
  - `results/`: Quartus 20.1 PPA, figure.
- **How to run**: `cd hardware/sim`, `iveri filelist`, `irun`.
- **Result**: all outputs match (2,197 cycles). Logic elements −72.8 %, total power −31.4 %, Fmax 125.41 MHz (highest of all designs). All verification levels pass; injected faults are detected.
