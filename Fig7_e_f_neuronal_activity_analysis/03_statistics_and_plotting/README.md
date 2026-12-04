# Neuronal activity analysis and plotting

[Return to figure overview](../README.md)

## Installation

Use Python 3 and install the downstream dependencies from the figure folder:

```bash
pip install -r requirements.txt
```

The preprocessing tools have their own installation instructions; see [image preprocessing](../01_preprocessing/README.md).

## 1. Reproduce Figure 7f

From the figure folder, run:

```bash
python 03_statistics_and_plotting/plot_group_curves.py
```

The script reads both CSVs in `02_processed_data` and writes combined and separate time-course plots (PNG and SVG) into `03_statistics_and_plotting/output`. It plots the supplied means and SEM without recalculation, smoothing or further statistical testing. Stimulus markers are placed at 0 and 20 s to match the manuscript panel.

## 2. Evoked neuronal response analysis

[neuronal_evoked_response.py](neuronal_evoked_response.py) is a portable adaptation of the first section of the original collaborator script. It accepts an Excel workbook containing frame-aligned, unnormalized neuronal fluorescence traces (first column time/frame; subsequent columns individual neurons). It requires explicit zero-based, end-exclusive stimulus frame intervals. Verify the input signal type and timing before use.

For example, the original script's settings can be supplied as:

```bash
python 03_statistics_and_plotting/neuronal_evoked_response.py ABI3.xlsx --frame-rate 28 --stim 5000 5500 --stim 8000 8500 --stim 11000 11500 --stim 14000 14500
```

These are historical example settings, not universal recording parameters. The input workbook is not included in this folder. The script displays diagnostic plots and prints descriptive and exploratory paired statistics; it does not reconstruct the cohort-level CSVs.

### Normalization and response selection

For each stimulus trial, F₀ is the mean fluorescence during the preceding 2 seconds. Calculate ΔF/F₀ = (F − F₀)/F₀. A trial is retained if its maximum normalized stimulus response exceeds 2 × baseline SD / F₀. Retained trials are aligned to stimulus onset and averaged, with SEM calculated across trials. These are not independent animal-level observations.

### Historical analysis settings

| Parameter | Manuscript | Original script |
| --- | --- | --- |
| Sampling rate | 27.87 Hz | 28 Hz |
| Stimulus duration | 20 s | 500 frames (17.86 s at 28 Hz) |
| F₀ window | 2 s | 2 s |
| Baseline for peak-minus-baseline | 2 s | 10 s |
| Response criterion | Peak exceeding 2 baseline SD | Same |

The portable adaptation retains the historical calculations, including the 10-second baseline used for response magnitude. It adds input validation and configurable paths and timing. It rejects missing frames rather than silently deleting them and shifting frame indices. It requires equal-length stimulus intervals and positive F₀. These safeguards can change behavior for invalid inputs. Exact agreement with the historical individual-neuron analysis has not been tested because its input workbook is not supplied.

The original script's later plotting sections require `Analysis bulk response.xlsx`, which is not supplied. One of those sections shades a 500-ms stimulus interval; this is not used by the standalone Figure 7f plotting script. The original source files are retained unchanged in [original_scripts](original_scripts/).

## 3. Spontaneous calcium events (Figure 7e)

[spontaneous_activity_reference.py](spontaneous_activity_reference.py) is a new reference implementation of the criteria described in the manuscript, not the historical script. It takes a CSV of already deconvolved baseline traces (first column time/frame, subsequent columns neurons), transforms each trace to z-scores and applies `scipy.signal.find_peaks` with height ≥2 and width ≥0.5 × sampling frequency. SciPy's default peak-width definition is used. It exports event counts and events per minute per neuron. No deconvolution or mouse-level aggregation is performed by this script.

```bash
python 03_statistics_and_plotting/spontaneous_activity_reference.py baseline_traces.csv --frame-rate 27.87 --output spontaneous_events.csv
```

The original Figure 7e data and script are not supplied; exact numerical reproduction is not established.
