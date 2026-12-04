# Laser speckle contrast imaging (LSCI)
### Functional hyperemia and CO₂ challenge | Figures 7k–l

Cortical perfusion was measured through a chronic cranial window to assess cerebrovascular responses to whisker stimulation and hypercapnia. The MATLAB workflow is based on the investigator-independent analysis tool described by Seker et al. (2021). The supplied code primarily documents functional hyperemia analysis; a dedicated CO₂ analysis script is not included.

## Experimental paradigm

![Experimental paradigm](workflow_figures/experimental_paradigm.png)

*Conceptual timeline; not experimental data. Two-minute stimulation intervals are reported in the Methods; the drawing does not resolve whether these refer to onset-to-onset or inter-stimulus gaps.*

| Acquisition | Setting |
|---|---|
| Imaging system | PeriCam PSI Z (Perimed) |
| Sampling frequency | 4.4 Hz |
| Reported cortical imaging area | 0.5 × 0.5 mm |
| Whisker stimulation | Five 40-s episodes, 1–2 Hz |
| Hypercapnia | 10% CO₂, 30% O₂ in air, 5 min |

## Automatic response detection

The binary recordings are converted into perfusion images. Four central regions of a 4 × 4 grid provide regional time courses. After manual spatial and temporal ROI selection, detrending, smoothing and Otsu thresholding are used to detect perfusion response epochs. Quantification windows are defined relative to detected response onset, not manually selected stimulus markers.

![Automatic detection](workflow_figures/automatic_detection.png)

*Illustrative maps and traces; not experimental data.*

| Parameter | Value |
|---|---|
| Baseline | −40 to −10 s |
| Response | +10 to +30 s |
| Minimum detected epoch duration | 25 s (shorter epochs may subsequently be rejected during cropping) |
| Drift correction cutoff | 0.004 Hz, as reported in Methods; helper implementation unavailable |
| Standardized image dimensions | 120 × 120 pixels |

## Spatial perfusion quantification

The supplied code performs two-pass rigid registration, crops and resizes the recording, corrects drift and censors artifacts before calculating pixel-wise baseline and response images. Relative perfusion changes are expressed as `(Pstim / Pbaseline − 1) × 100` and averaged across accepted epochs. The summary script calls a separate group-averaging function; animal-level aggregation is described in the Methods but cannot be independently verified from the supplied functions.

![Perfusion normalization](workflow_figures/perfusion_normalization.png)



## Explore the analysis

- [Data and OSF download instructions](data/README.md)
- [Step-by-step MATLAB workflow](HOW_TO_USE.md)
- [Main scripts](scripts/README.md)
- [Helper functions](utils/README.md)
- [Dependencies and reproducibility notes](DEPENDENCIES.md)

The original MATLAB files are preserved unchanged. The supplied snapshot is not self-contained: additional original helper functions and the Perimed binary reader are needed. The workflow has been reviewed statically, not executed end to end. The manuscript reports MATLAB R2016b; the earlier repository README reports R2023a. Compatibility with either release has not been independently tested here.

## Reference and attribution

Seker, F. B., Fan, Z., Gesierich, B., Gaubert, M., Sienel, R. I. & Plesnila, N. Neurovascular reactivity in the aging mouse brain assessed by laser speckle contrast imaging and 2-photon microscopy: quantification by an investigator-independent analysis tool. *Front. Neurol.* **12**, 745770 (2021). [DOI](https://doi.org/10.3389/fneur.2021.745770) · [PubMed](https://pubmed.ncbi.nlm.nih.gov/34858312/).

The investigator-independent MATLAB analysis tool was originally developed by Dr. Benno Gesierich, as acknowledged in the original repository documentation. Please cite the methodological publication, the associated ABI3 manuscript and the [OSF data resource](https://doi.org/10.17605/OSF.IO/SYZGA) when using the analysis. Original documentation is retained in [documentation/original_readmes](documentation/original_readmes/).
