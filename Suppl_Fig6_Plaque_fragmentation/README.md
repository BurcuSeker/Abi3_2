# Supplementary Figure 6 — Plaque morphology and fragmentation

Methoxy-X04-positive amyloid deposits were reconstructed as three-dimensional surfaces in Imaris. Individual object volumes were extracted to characterize amyloid aggregate size distributions in Abi3+/+; APPPS1 and Abi3KI/+; APPPS1 mice.

## Conceptual workflow

![Volume-based amyloid analysis](workflow_figures/conceptual_workflow.png)

Objects >1,000 µm³ were operationally classified as compact plaques, whereas objects ≤1,000 µm³ were classified as diffuse or fragmented Aβ. This volume-based classification does not directly measure physical fragmentation or plaque compactness.

## Experimental illustration

![Original Imaris rendering](workflow_figures/imaris_workflow.png)

Representative Imaris rendering of Methoxy-X04-positive objects in the selected 200–1,000 µm³ volume interval. This illustration is not the full measurement dataset.

## Volume distribution analysis

Histograms were normalized within the full 0–80,000 µm³ range using 10 µm³ bins. The 200–1,000 µm³ interval was displayed to visualize smaller objects. KDE curves were fitted within this interval and rescaled to the corresponding global histogram densities (bandwidth factor 0.2).

![Volume density histograms](03_statistics_and_plotting/output/volume_density_histograms.png)

![KDE comparison](03_statistics_and_plotting/output/volume_kde_overlay.png)

These plots describe pooled object distributions; they do not represent animal-level inferential statistics.

## Explore the analysis

- [Imaris reconstruction](01_imaris_analysis/README.md)
- [Source volume measurements](02_data/README.md)
- [Python analysis and reproduction instructions](03_statistics_and_plotting/README.md)
- [Numerical summary](03_statistics_and_plotting/output/volume_distribution_summary.csv)

Python 3.11 (Spyder, Anaconda); pandas, NumPy, Matplotlib and SciPy.
