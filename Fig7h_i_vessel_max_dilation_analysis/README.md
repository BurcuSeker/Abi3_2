# Whisker-evoked vascular dilation and response kinetics

**ABI3 study · Figures 7h–i**

## Scientific overview

Neurovascular coupling was assessed by in vivo two-photon microscopy in awake, head-fixed mice. Vessel diameter and neuronal calcium signals were recorded simultaneously in the barrel cortex. This workflow focuses on the amplitude and temporal kinetics of whisker-evoked dilation in arterioles and arteriole–capillary transition zones near active layer 2/3 neurons.

## Experimental paradigm

Following cranial window implantation and intracortical AAV-syn-jGCaMP8m injection, Texas Red-conjugated dextran (3 kDa) was administered subcutaneously on the imaging day to visualize the vasculature.

| Acquisition parameter | Setting |
| --- | --- |
| Microscope | Leica SP8 DIVE |
| Imaging depth | Approximately 240 µm |
| Frame size | 512 × 512 pixels |
| Sampling rate | 27.87 Hz |
| Excitation | 940 nm (GCaMP8m); 1045 nm (Texas Red) |
| Initial baseline recording | 3 min |
| Whisker stimulation | 5 Hz, 80 ms pulses, 20 s |
| Vessel diameter range | 11–22 µm (reported average diameters) |

## Analysis workflow

![Conceptual workflow of simultaneous neuronal and vascular imaging and quantification of vessel dilation](workflow_figures/conceptual_workflow.svg)

*Conceptual illustration of simultaneous neuronal calcium imaging and vessel diameter measurements within the same imaging field, followed by vascular response quantification. The imaging field and diameter trace are schematic, not experimental data.*

VasoMetrics measures vessel diameter using fluorescence profiles across multiple perpendicular cross-lines along the vessel. The exported time series is processed using the original custom Python script, which applies a centered rolling median and normalizes diameter to the selected prestimulation baseline. Response intervals are entered manually.

## Quantified parameters

| Manuscript panel | Measurement | Definition |
| --- | --- | --- |
| Fig. 7h | Maximum dilation (%) | Largest normalized diameter during the selected response interval minus 100 |
| Fig. 7i | Time to peak (s) | Elapsed time from the specified baseline end to maximum diameter |

The intended baseline-relative dilation is 100 × (Dpeak / Dbaseline − 1). The script uses the mean rolling-median diameter during the selected baseline. Frame indexing should be checked when applying the historical script to new data.

## Explore the analysis

| Resource | Contents |
| --- | --- |
| [Preprocessing and diameter analysis](01_preprocessing/README.md) | VasoMetrics instructions, Python processing and implementation notes |
| [Original Python script](01_preprocessing/051224_WorkingWhiskerStimScriptWithPictures_WithAverageTimetoDilation_timeto10-.py) | Interactive vessel diameter analysis |
| [Processed data](02_processed_data/README.md) | Dataset description and genotype groups |
| [Figure 7h source values](02_processed_data/Fig8h_max_vessel_dilation_percent.csv) | Maximum dilation (%) |
| [Figure 7i source values](02_processed_data/Fig8i_time_to_peak_dilation_seconds.csv) | Time to peak (s) |
| [Statistics and plotting](03_plotting/README.md) | Original GraphPad Prism projects |
| [Example imaging data (OSF)](https://doi.org/10.17605/OSF.IO/SYZGA) | Study imaging resource |
| [Neuronal calcium analysis](../Fig7_e_f_neuronal_activity_analysis/README.md) | Related Figures 7e–f |

The CSV filenames retain the earlier figure numbering for continuity. Each contains 44 measurements across the three genotypes (15, 16 and 13). The measurement counts should not be interpreted as animal counts without consulting the manuscript. The supplied final CSV values match the input tables in the uploaded Prism projects. Raw-to-final reproduction has not been independently established.

## Software and reference

- [Fiji/ImageJ](https://imagej.net/software/fiji/) and [VasoMetrics](https://github.com/mcdowellkonnor/Vasometrics)
- Python (original interactive script, Spyder/Anaconda)
- GraphPad Prism

McDowell KP, Berthiaume AA, Tieu T, Hartmann DA & Shih AY. VasoMetrics: unbiased spatiotemporal analysis of microvascular diameter in multi-photon imaging applications. *Quant. Imaging Med. Surg.* **11**, 969–982 (2021). [DOI: 10.21037/qims-20-920](https://doi.org/10.21037/qims-20-920).
