# Arterial amyloid-β quantification

**ABI3 study · Figure 5c–e**

## Overview

This analysis investigates arterial vascular markers and vessel-associated amyloid-β (Aβ) deposition in the ABI3 study. Multichannel fluorescence microscopy images are analyzed using **BoundingBoxer**, a semi-automated Fiji/ImageJ macro that defines arterial regions from α-smooth muscle actin (αSMA) and CD31 signals and quantifies marker-positive areas within the resulting vascular mask.

## Image analysis workflow

![Conceptual overview of arterial amyloid-beta quantification](workflow_figures/conceptual_workflow.png)

*Conceptual schematic of arterial marker distribution, bounding-box-based vascular mask definition and vascular Aβ quantification. Not experimental data.*



1. Generate a two-dimensional maximum-intensity projection of the multichannel image.
2. Identify candidate arteries from αSMA staining and manually review the selected regions.
3. Generate a bounding rectangle around each selected artery.
4. Combine the αSMA and background-corrected CD31 signals and threshold the resulting image to define the vascular mask, independently of Aβ.
5. Segment and measure αSMA-, CD31- and Aβ-positive areas within the vascular mask.
6. Export individual image-level measurement CSV files and save the segmentation ROIs.

## Experimental workflow

![Experimental arterial segmentation workflow](workflow_figures/experimental_workflow.png)

*Illustrative segmentation workflow using an experimental microscopy image; independently generated masks, not native Fiji macro output. Channel mapping remains to be confirmed.*

[View the Fiji user manual](01_image_processing/README.md).

## Quantified parameters

| Manuscript panel | Measurement | Calculation |
| :--- | :--- | :--- |
| Fig. 5c | CD31-positive area | CD31 area (µm²) |
| Fig. 5d | Relative αSMA area | αSMA-positive area / CD31-positive area |
| Fig. 5e | Relative arterial Aβ area | Aβ-positive area / CD31-positive area |

Marker-positive areas are measured in two dimensions. The ratios describe relative areas within the vascular region and do not represent direct pixel-wise colocalization. Individual measurement CSVs are subsequently collated for normalization and statistical analysis.

## Explore the analysis

| Resource | Contents |
| :--- | :--- |
| [Image processing and user manual](01_image_processing/README.md) | Software requirements, image preparation, segmentation settings and step-by-step Fiji instructions |
| [BoundingBoxer macro](01_image_processing/BoundingBoxer.ijm) | Fiji/ImageJ analysis code |
| [Source data](02_data/) | Manuscript measurement data |
| [Statistics and plotting](03_statistics_and_plotting/) | Statistical analysis and figure files (pending addition) |
| [Example microscopy images](https://doi.org/10.17605/OSF.IO/SYZGA) | Example image data available through OSF |

## Software

- [Fiji/ImageJ](https://imagej.net/software/fiji/)
- [CLIJ2](https://clij.github.io/clij2/) extension and a compatible OpenCL device

For installation, channel configuration, calibration and safe execution of the macro, consult the [BoundingBoxer user manual](01_image_processing/README.md).

The supplied macro is the recovered analysis version; complete reproduction of the historical image-to-figure workflow has not yet been verified.
