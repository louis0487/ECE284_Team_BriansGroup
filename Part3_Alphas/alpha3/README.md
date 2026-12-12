# alpha3 — Reset-free kernel switching (added after the poster session)

- **Idea**: the baseline resets the whole core for 13 cycles before every kernel position only to re-arm the weight capture in the PEs. A 1-cycle `reload` input on `mac_tile`, driven by the unused instruction bit `inst[4]`, replaces this reset.
- **Type**: hardware.
- **Files**: `hardware/verilog` (changed: `mac_tile.v`, `mac_row.v`, `mac_array.v`, `corelet.v`, `core_tb.v`), `hardware/sim`, `results/` (cycle counts with reset vs. reload, Quartus 20.1 PPA, `PPA_all_designs.pdf`).
- **How to run**: `cd hardware/sim`, `iveri filelist`, `irun`.
- **Result**: identical outputs; 2,188 → 2,080 cycles per layer (−108, −4.9 %); FPGA results within 2 % of the baseline, no extra registers.
- This alpha was shown as "in progress" on the poster and completed afterwards; it is described in Section 3.3 of the report.
