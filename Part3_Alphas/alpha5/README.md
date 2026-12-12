# alpha5 — OFIFO read/write overlap

- **Idea**: pop each OFIFO row as soon as it is valid (and write it to pmem the next cycle) instead of waiting a fixed 20 cycles after execution and then reading all 36 rows. Testbench-only change.
- **Type**: hardware (testbench schedule).
- **Files**: `hardware/verilog` (RTL as in Part 1, new `core_tb.v`), `hardware/sim`, `results/` (logs, schedule figures).
- **How to run**: `cd hardware/sim`, `iveri filelist`, `irun`.
- **Result**: all outputs match; 2,188 → 1,837 cycles (−351); one kernel position 95 → 56 cycles from the start of execution; the OFIFO never holds more than 10 rows, so depth 16 would suffice.
