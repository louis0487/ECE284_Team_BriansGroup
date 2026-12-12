# alpha6 — Cosine-annealing learning rate

- **Idea**: with a constant learning rate of 0.01 (100 epochs) the 4-bit model stays below 90 %. Cosine annealing from 0.01 to 1e-5 over 150 epochs (SGD, momentum 0.9, weight decay 5e-4) lets the 4-bit weights settle.
- **Type**: software.
- **Files**:
  - `software/VGG16_QAT_constant_lr_100ep.ipynb` / `.pdf`: constant-learning-rate run, **89.03 %** test accuracy.
  - The cosine run is the Part 1 notebook, `Part1_Vanilla/software/VGG16_Quantization_Aware_Training.ipynb` / `.pdf`: **91.67 %** test accuracy (92.56 % validation).
  - `software/result/`: constant-rate checkpoint and training history, and the cosine training history.
- **How to run**: open the notebooks in Colab (they mount the team Drive for data and checkpoints).
- **Result**: test accuracy 89.03 % → 91.67 %.
