# In vivo neuronal calcium activity analysis

**Figures 7e–f | ABI3 study**

## Scientific overview

Neuronal calcium activity and accompanying vascular diameter changes were recorded using awake in vivo two-photon microscopy during whisker stimulation. Spontaneous neuronal activity and stimulus-evoked calcium responses were quantified to characterize neuronal function across experimental genotypes.

![Conceptual workflow of neuronal calcium activity analysis](workflow_figures/conceptual_workflow.png)

*Conceptual illustration of neuronal detection, trace extraction and spontaneous and stimulus-evoked activity analysis. Traces are schematic.*

## Experimental paradigm

GCaMP8m fluorescence and Texas Red-labeled vasculature were recorded in the same imaging field at approximately 240 µm cortical depth (512 × 512 pixels, 27.87 Hz). Following a 3-minute baseline, whisker stimulation was delivered at 5 Hz (80 ms pulses; 20-second stimulation period as described in the manuscript).

## Image processing and calcium trace analysis

| Step | Software | Purpose |
| --- | --- | --- |
| 1 | [NoRMCorre](https://github.com/flatironinstitute/NoRMCorre) | Motion correction |
| 2 | [DeepCAD](https://github.com/cabooster/DeepCAD) | Video denoising |
| 3 | [Suite2p](https://github.com/MouseLand/suite2p) | Neuronal detection and fluorescence trace extraction |
| 4 | Python | Spontaneous event detection and stimulus-aligned response analysis |

Spontaneous events were identified following deconvolution and z-score transformation (peak height ≥2 SD; minimum peak width 0.5 s). Stimulus-evoked activity was quantified using ΔF/F₀ normalization to the 2-second prestimulus fluorescence baseline, with responses selected according to baseline variability.

## Quantified parameters

| Manuscript panel | Measurement |
| --- | --- |
| Figure 7e | Spontaneous calcium event frequency |
| Figure 7f (upper) | Stimulus-evoked neuronal ΔF/F₀ |
| Figure 7f (lower) | Vessel diameter dynamics (µm) |

## Reproduction of Figure 7f

![Neuronal calcium and vessel diameter group curves](03_statistics_and_plotting/output/neuronal_calcium_and_vessel_diameter.png)

*Time courses generated from the supplied group means and SEM. Dashed lines indicate the manuscript stimulation interval.*

## Explore the analysis

| Resource | Content |
| --- | --- |
| [Image preprocessing](01_preprocessing/README.md) | Published software and workflow |
| [Processed data](02_processed_data/README.md) | Group means and SEM for both time courses |
| [Analysis and plotting](03_statistics_and_plotting/README.md) | Python scripts, parameter definitions and instructions |
| [OSF data repository](https://doi.org/10.17605/OSF.IO/SYZGA) | Original/example microscopy recordings |

**Reproducibility scope:** Figure 7f curves are reproducible from the provided CSVs. The upstream image-processing configurations, trace-to-group aggregation and original Figure 7e analysis are not fully reconstructed here. A reference implementation of the manuscript's spontaneous event detection criteria is provided separately. The historical evoked-response script uses analysis windows that differ from the manuscript description; see the [analysis documentation](03_statistics_and_plotting/README.md).
