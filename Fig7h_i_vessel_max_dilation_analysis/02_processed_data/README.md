# Figure 8h–i — Vessel Dilation Data

This folder contains the numerical data used to generate Figures 8h and 8i of the ABI3 manuscript.

Vessel diameter changes during whisker stimulation were measured from in vivo two-photon microscopy recordings using **VasoMetrics in Fiji/ImageJ**. The resulting diameter measurements were processed using Python to calculate the vessel responses.

## Data Files

| File | Measurement |
|---|---|
| `Fig8h_max_vessel_dilation_percent.csv` | Maximum vessel dilation (%) during whisker stimulation |
| `Fig8i_time_to_peak_dilation_seconds.csv` | Time required to reach maximum vessel dilation (seconds) |

Both datasets contain measurements from three experimental groups:

- Abi3+/+; C57BL/6J
- Abi3+/+; APPPS1
- Abi3KI/+; APPPS1

The number of measurements per group is 15, 16, and 13, respectively.

## Data Processing

1. Vessel diameters were measured from two-photon recordings using VasoMetrics.
2. Diameter traces were processed and normalized to prestimulation baseline values using Python.
3. Maximum vessel dilation and time to peak were calculated for the whisker-stimulation responses.
4. The resulting values were compiled for statistical analysis and plotting.

The CSV files were exported from the Excel datasets used for the manuscript figures. **The plotted numerical values were preserved without modification.**

Details of the image-processing and Python analysis are provided in the [01_image_processing](../01_image_processing/) folder.

Statistical methods are described in the accompanying manuscript.

## Example Data

Example microscopy recordings for testing the image-processing workflow are available on OSF.

**OSF DOI:** [10.17605/OSF.IO/SYZGA](https://doi.org/10.17605/OSF.IO/SYZGA)
