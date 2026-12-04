# Microglia–Aβ association in relation to plaque volume

**ABI3 study · Figure 4e**

## Scientific overview

Methoxy-X04–positive amyloid plaques were reconstructed as 3D surfaces in Imaris. For each plaque, the total Iba1 fluorescence signal within the spatial volume defined by the plaque surface was extracted using the Imaris statistical parameter *Intensity Sum [Iba1 channel]*. Plaque-associated microglial signal was analyzed in relation to individual plaque volume.

![Conceptual workflow](workflow_figures/conceptual_workflow.png)

*Conceptual illustration of plaque-defined spatial restriction of Iba1 intensity measurements. Only the signal within the reconstructed plaque is quantified.*

## Experimental image analysis

![Representative Imaris renderings](workflow_figures/imaris_workflow.png)

*Representative 3D renderings of Methoxy-X04–positive amyloid plaques (blue), Iba1-positive microglia (grey) and DRAQ5-labeled nuclei (magenta). DRAQ5 is shown for context and was not included in the quantitative analysis. The images are representative examples, not sequential processing stages.*

## Quantified parameters

| Parameter | Description |
| --- | --- |
| Plaque volume (µm³) | Volume of the reconstructed Methoxy-X04-positive surface; plaques ≥1,000 µm³ |
| Microglial intensity sum (a.u.) | Sum of Iba1 voxel intensities within the plaque surface |

The intensity sum is an integrated fluorescence measurement, not a direct measure of microglial cell number, contact area or engulfment. No additional intensity normalization is applied in the analysis script.

## Correlation analysis

Plaque volume and Iba1 intensity sum were compared using genotype-specific Spearman correlations following sequential 1.5 × IQR filtering of volume and intensity sum. Scatter plots with linear regression fits visualize the relationship. See the analysis documentation for the statistical approach and its limitations.

## Explore the analysis

| Resource | Contents |
| --- | --- |
| [Imaris analysis](01_imaris_analysis/README.md) | Surface reconstruction and intensity extraction |
| [Source data](02_data/README.md) | Original plaque-level measurements |
| [Statistics and plotting](03_statistics_and_plotting/README.md) | Standalone Python script and execution instructions |
| [Reproduced Figure 4e](03_statistics_and_plotting/output/Fig4e.svg) | Scatter plot and regression lines |
| [Statistical results](03_statistics_and_plotting/output/Fig4e_statistics.csv) | Correlations and sample counts |
