# Plaque diffusivity — intensity-based analysis of amyloid plaques

**ABI3 study · Figures 3h–i**

## Scientific overview

Methoxy-X04–positive amyloid plaques were reconstructed in three dimensions using Imaris. To characterize plaque diffusivity, reconstructed plaques with volumes ≥1,000 µm³ were selected. Median and maximum voxel fluorescence intensities were extracted from individual plaque surfaces for intensity profiling and comparison between experimental groups.

![Conceptual overview of plaque intensity profiling](workflow_figures/conceptual_workflow.png)

*Conceptual illustration of plaque selection and voxel intensity measurements. No separate plaque core or halo segmentation is performed.*

## Experimental image analysis

![Representative Methoxy-X04 fluorescence and Imaris plaque surfaces](workflow_figures/plaque_imaris_annotated%20%281%29.png)

*Representative experimental images from different fields of view showing Methoxy-X04 fluorescence and Imaris surface reconstruction of plaques ≥1,000 µm³. Scale bars are retained from the original images.*

The workflow comprises three-dimensional surface reconstruction, volume-based plaque selection, extraction of median and maximum voxel intensities, and export of object-specific measurements for subsequent analysis.

## Quantified parameters

| Manuscript panel | Measurement | Visualization |
| :--- | :--- | :--- |
| Fig. 3h | Median voxel intensity per plaque | Probability-density histogram (30 bins per genotype) and kernel density estimation |
| Fig. 3i | Maximum voxel intensity per plaque | Boxplot with individual plaque values |

Median intensity represents the 50th percentile of voxel fluorescence intensities within a reconstructed plaque; maximum intensity is the highest recorded voxel intensity. These are fluorescence-based descriptors of plaque morphology, not direct measurements of molecular diffusion or separate core/halo volumes. No additional intensity normalization is applied in the plotting scripts.

## Explore the analysis

| Resource | Contents |
| :--- | :--- |
| [Source data](02_data/) | Imaris-derived plaque measurements and data description |
| [Statistics and plotting](03_statistics_and_plotting/) | Python scripts, dependencies and execution instructions |
| [Figure 3h](03_statistics_and_plotting/output/Fig3h.svg) | Reconstructed median-intensity plot |
| [Figure 3i](03_statistics_and_plotting/output/Fig3i.svg) | Reconstructed maximum-intensity plot |

## Software

- Imaris — 3D surface reconstruction and object-specific measurements
- Python 3.11 (original analysis in Spyder/Anaconda) — pandas, NumPy, Matplotlib, seaborn and SciPy

The supplied scripts reproduce the original pooled plaque-level statistical approach (Kolmogorov–Smirnov and two-sided Mann–Whitney U tests), without adjustment for clustering within animals. Maximum recorded intensity reaches the 16-bit ceiling in some plaques. See the [analysis documentation](03_statistics_and_plotting/README.md) for implementation details.

This page covers plaque diffusivity only; the supplementary Aβ fragmentation and volume-distribution analysis is documented separately.
