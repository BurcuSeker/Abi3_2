# Vessel Diameter Analysis During Whisker Stimulation

[Return to figure overview](../README.md)

## Overview

This folder documents how vessel-diameter responses to whisker stimulation were measured from in vivo two-photon recordings in the ABI3 study. Neuronal calcium activity and vessel dynamics were recorded during sensory stimulation to investigate neurovascular coupling (NVC). **The script described here analyzes vessel diameter; it does not process neuronal calcium signals.**

The analysis comprises two stages:

1. **Fiji/ImageJ with VasoMetrics:** measure vessel diameter in successive image frames and export the measurements as CSV.
2. **Python:** process the diameter time series, normalize it to the prestimulation baseline, calculate dilation metrics, and export results and plots.

Example imaging data are linked below. The final values used for the manuscript's maximum-dilation and time-to-peak panels are provided separately in [`../02_processed_data/`](../02_processed_data/).

## 1. Example Data

**Open Science Framework (OSF): [10.17605/OSF.IO/SYZGA](https://doi.org/10.17605/OSF.IO/SYZGA)**

This is the study's repository for example microscopy data. To test the workflow, select an appropriate vessel time-series recording from the repository, then extract its diameter measurements using VasoMetrics. The exact availability and compatibility of a ready-made VasoMetrics CSV for this script have not been independently confirmed.

## 2. Software and Reference

- **[Fiji/ImageJ](https://imagej.net/software/fiji/)** — to open the vessel recordings and export diameter measurements.
- **[VasoMetrics](https://github.com/mcdowellkonnor/Vasometrics)** — the ImageJ/Fiji macro used for vessel-diameter quantification. Download/install it from its official repository; the VasoMetrics macro is not redistributed with this analysis.
- **Python 3**, with `pandas`, `numpy`, `scipy`, `matplotlib`, `seaborn`, and `openpyxl`. A desktop Python environment supporting Tkinter and a Qt Matplotlib backend is needed for the script's interactive dialogs.

Install the Python packages with:

```bash
pip install pandas numpy scipy matplotlib seaborn openpyxl PyQt5
```

**VasoMetrics reference:** McDowell KP, Berthiaume AA, Tieu T, Hartmann DA, Shih AY. *VasoMetrics: unbiased spatiotemporal analysis of microvascular diameter in multi-photon imaging applications.* Quantitative Imaging in Medicine and Surgery. 2021;11(3):969–982. [doi:10.21037/qims-20-920](https://doi.org/10.21037/qims-20-920).

### VasoMetrics software, attribution, and redistribution

VasoMetrics is third-party software developed by its original authors. Its source and installation instructions are available from the **[official VasoMetrics GitHub repository](https://github.com/mcdowellkonnor/Vasometrics)**.

An explicit software redistribution license could not be identified in that repository when this documentation was prepared. **For this reason, `VasoMetrics.ijm` is not included or redistributed here.** Users should obtain it directly from the developers and consult the official repository for its terms of use. Please cite the McDowell et al. (2021) publication above when reporting analyses performed with VasoMetrics.


## 3. Step 1 — Measure Vessel Diameter with VasoMetrics

1. Open a two-photon vessel time-series recording in Fiji. Check that image frames represent **time**, and inspect the recording for motion or tracking artifacts.
2. Verify the image's spatial calibration in **Analyze → Set Scale**. Without calibration, the macro may report pixels rather than micrometers.
3. Run **VasoMetrics**, then draw a through-line following the center of the target vessel.
4. Set the cross-line length and spacing as prompted. VasoMetrics places perpendicular cross-lines along the vessel and estimates diameter from the **full width at half maximum (FWHM)** of each fluorescence profile.
5. Inspect the cross-line placement and measurements. Export the VasoMetrics Results table as a **CSV file**, and repeat for the recordings being analyzed.

The VasoMetrics table contains a frame identifier, a mean diameter across cross-lines, an SD across cross-lines, and individual cross-line diameter measurements. Retain the source files and record the spatial scale, acquisition frame interval, through-line position, and cross-line settings for reproducibility.

### CSV format expected by the Python script

The supplied Python script reads a VasoMetrics-derived CSV with these exact column names:

| Required column | Meaning |
| --- | --- |
| `Frame` | Sequential frame number |
| `Mean (microns)` | Mean vessel diameter per frame, in µm |
| `SD` | Variation of the cross-line diameter measurements for that frame, in µm |

Column names can differ between Fiji/VasoMetrics exports. **Confirm the headings and measurement units before running the Python script.** The script expects `Mean (microns)` specifically.

## 4. Step 2 — Process Whisker-Evoked Vessel Responses in Python

**Original script (filename unchanged):**

[051224_WorkingWhiskerStimScriptWithPictures_WithAverageTimetoDilation_timeto10-.py](051224_WorkingWhiskerStimScriptWithPictures_WithAverageTimetoDilation_timeto10-.py)

Open this script in Spyder or another Python environment and run it. It opens dialogs for selecting a CSV and entering analysis settings.

### Parameters entered by the user

- **Frame interval (seconds):** elapsed time between consecutive imaging frames.
- **Rolling-median window:** number of frames used to smooth the diameter trace.
- **Number of stimulation periods:** number of epochs to analyze in the selected recording.
- **Baseline frame ranges:** prestimulation frame intervals, specified for each epoch.
- **Stimulation end frames:** the end frame of each analysis period.
- **Optional filter:** Butterworth, Savitzky–Golay, or none; additional filter settings are requested when applicable.

**Stimulation epochs are entered manually.** The script does not detect whisker stimulation from the imaging signal automatically. Use the actual stimulus timing of the recording.

### Calculations performed

The script:

1. Reads the mean vessel diameter across imaging frames.
2. Applies a centered rolling-median window.
3. Calculates the mean diameter during each selected baseline period.
4. Expresses the rolling-median diameter as a percentage of that baseline:

   `Normalized diameter (%) = 100 × diameter / baseline diameter`

5. Computes the largest normalized diameter during the defined response period. **Maximum dilation (%)** is calculated as the maximum normalized value minus 100.
6. Determines **time to peak (seconds)** from the specified baseline-end frame to the frame of maximum diameter.
7. Calculates additional descriptive metrics, including a median normalized diameter and a first crossing of 10% of the maximum dilation amplitude.
8. Exports the per-epoch measurements to Excel and creates diameter-response plots.

The optional Fiji/Jython section attempts to export representative image frames from the original recording. This is **not required** to calculate diameter-response metrics. It needs additional software setup and installation-specific paths.

### Output files

For each stimulation period, the script can save an Excel table with the time course and calculated metrics. It also offers PNG export of combined and per-epoch diameter plots through save dialogs.

The saved Excel columns include `Normalized Mean (%)`, `Max Diameter Change (%)`, and `Time to Peak (sec)`.

## 5. Relationship to the Manuscript Data

The final plotted numerical measurements are provided in [`../02_processed_data/`](../02_processed_data/):

| Data file | Measurement |
| --- | --- |
| [`Fig8h_max_vessel_dilation_percent.csv`](../02_processed_data/Fig8h_max_vessel_dilation_percent.csv) | Maximum vessel dilation during whisker stimulation (%) |
| [`Fig8i_time_to_peak_dilation_seconds.csv`](../02_processed_data/Fig8i_time_to_peak_dilation_seconds.csv) | Time to peak dilation (seconds) |

These CSVs were exported from the final compiled Excel datasets, without changing the plotted values. The Python script processes **one vessel-diameter recording at a time**; combining recordings into the three genotype groups is a separate data-compilation step. The accompanying manuscript describes the statistical analysis.

## 6. Notes for Reproducing the Analysis

The provided Python file documents the original analysis implementation. Before using it to generate new quantitative measurements, note the following code behavior:

- The script calculates and exports response metrics **before** applying the optional Butterworth or Savitzky–Golay filters; the filtered curves therefore may not use precisely the same signal as the saved metrics.
- The column called `Median Diameter Change (%)` currently stores the **median normalized diameter**; a percentage *change* would require subtracting 100.
- The column called `Average Time to Dilation (sec)` identifies a **first threshold-crossing time for an individual epoch**, not an average over multiple epochs. Frame-index alignment also needs checking when using a new recording.
- The SD shading in normalized percentage plots is taken from the unnormalized `SD` column; it is not automatically converted to percent.
- The optional image-export functionality contains setup-specific Fiji/Jython paths. It has not been independently verified on the example OSF recordings.

These notes concern re-running the processing script and **do not change the deposited manuscript plot values**. For the published results, use the final CSVs in `02_processed_data`.
