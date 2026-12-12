# Part1_Vanilla/hardware/sim

```
iveri filelist
irun
```

| File | Content |
|---|---|
| `filelist` | design files and `../verilog/core_tb.v` |
| `activation.txt` | 36 padded input pixels (6×6) of `features[27]`, 8 channels × 4 bit |
| `weight_kij0.txt` .. `weight_kij8.txt` | 8×8 weights of each kernel position |
| `psum.txt` | expected psums of every kernel position (line `kij*36+nij` = psum SRAM address) |
| `acc_address.txt` | psum SRAM addresses summed for each of the 16 output pixels (fixed by the layer shape, not by the data) |
| `reference/out_acc.txt`, `reference/out.txt` | expected outputs after accumulation and after ReLU, for reference only |

`core_tb.v` computes the expected outputs after accumulation and after ReLU from `psum.txt`, so only `activation.txt`, `weight_kij*.txt` and `psum.txt` carry data. If `psum.txt` holds only the 16 final outputs instead, the testbench uses it as the expected ReLU output and skips the per-psum check.

Expected output (2,188 cycles):

```
############ psum Data matched: all 324 psums in the psum SRAM match psum.txt ##############
 1-th accumulated output featuremap Data matched! :D   ... (16)
 1-th output featuremap Data matched! :D               ... (16)
############ No error detected ##############
```
