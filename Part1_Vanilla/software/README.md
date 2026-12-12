# Part1_Vanilla/software

- `VGG16_Quantization_Aware_Training.ipynb` / `.pdf`: 4-bit weights and activations, VGG16 on CIFAR-10, 150 epochs with cosine-annealing learning rate (Colab).
  - Best checkpoint: **91.67 %** test accuracy (92.56 % validation).
  - `print(model)`: `features[27]` is `QuantConv2d(8, 8, kernel_size=(3, 3))`, followed directly by ReLU (`features[28]` is `Identity`, no batch normalization).
  - `psum_recovered` (with ReLU) vs. the next layer's pre-hooked input: max abs error 4.8e-07 (< 1e-5).
- `models/`: `vgg_quant.py`, `quant_layer.py` (the squeezed layer).
- `result/VGG16_quant_part1_150epochs/`: best checkpoint and training history.
- `txt/`: exported 4-bit weights and quantization parameters of every layer (`weights_int4/features_27_weight_int4.txt` is the squeezed layer).

The hardware stimulus in `../hardware/sim/` was generated from this checkpoint. The constant-learning-rate run (89.03 %, below 90 %) is kept in `Part3_Alphas/alpha6` for comparison.
