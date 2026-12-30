# SSGA

MATLAB implementation of **[GAN-Based Synthetic Solution Generation Framework for Expensive High-Dimensional Many-Objective Optimization](https://doi.org/10.1109/TETCI.2026.3768372)**, published in *IEEE Transactions on Emerging Topics in Computational Intelligence*.

SSGA uses an archive of evaluated solutions to train generative adversarial networks (GANs). Early in the search, it generates candidates within neighborhoods and uses clustering to select solutions for evaluation. Later, it splits the decision variables into groups and combines generated partial solutions into full candidates.

## Run SSGA in PlatEMO

1. Install MATLAB with the Statistics and Machine Learning Toolbox. SSGA uses `pdist2`, `evalclusters`, `kmeans`, `unifrnd`, and `normrnd`.
2. Download [PlatEMO](https://github.com/BIMK/PlatEMO). Copy the [SSGA](SSGA/) folder containing `SSGA.m` into the framework's `Algorithms` directory. Keep the helper files together in that folder.
3. In MATLAB, change the current folder to the directory containing `platemo.m`. Try the following example with five objectives and 100 decision variables.

```matlab
rng(1, 'twister')
[Dec, Obj, Con] = platemo('algorithm', @SSGA, 'problem', @DTLZ2, ...
    'M', 5, 'D', 100, 'N', 70, 'maxFE', 200);
```

The outputs contain decision variables, objective values, and constraint values, respectively. The example illustrates the interface. For comparisons with the paper, use its problem settings and evaluation budgets.

## Implementation

- [SSGA.m](SSGA/SSGA.m) initializes the archive and switches stages at 60% of the evaluation budget by default.
- [EnvironmentalSelection.m](SSGA/EnvironmentalSelection.m) selects candidates using discriminator scores and k-means clustering.
- [GAND4.m](SSGA/GAND4.m) implements the generator, discriminator, training updates, and candidate ranking in MATLAB. It sets the training length to five epochs internally.
- [DiversityOP2.m](SSGA/DiversityOP2.m) and [DiversityOP.m](SSGA/DiversityOP.m) group decision variables and assemble candidate solutions.

## Citation

If you use this implementation in your research, please cite the paper.

**GAN-Based Synthetic Solution Generation Framework for Expensive High-Dimensional Many-Objective Optimization**. *IEEE Transactions on Emerging Topics in Computational Intelligence*. DOI [10.1109/TETCI.2026.3768372](https://doi.org/10.1109/TETCI.2026.3768372).
