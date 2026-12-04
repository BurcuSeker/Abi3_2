# MATLAB workflow

This guide describes the original script sequence. It is conditional on obtaining all dependencies in [DEPENDENCIES.md](DEPENDENCIES.md). It is not a tested turnkey execution recipe.

## Preparation

1. Download example binary recordings from [OSF](https://doi.org/10.17605/OSF.IO/SYZGA) and arrange them as in [data/README.md](data/README.md).
2. Open MATLAB and set Current Folder to `Fig7_k_l_LSCI_analysis`.
3. Add the original external tools and helper functions to the MATLAB path. Verify the dependencies before analysis.
4. Run each step interactively in order, inspecting outputs before proceeding. Use a copy of the input data.

```matlab
% Run from the project root in the MATLAB Command Window.
run(fullfile(pwd,'scripts','01_setup_project.m'))
```

Some numbered scripts clear workspace variables. Before a subsequent step, restore needed paths from the project root without rerunning setup (which clears the workspace):

```matlab
baseDir = pwd; % confirm this is the project root
 dirData = fullfile(baseDir,'data');
 dirResults = fullfile(baseDir,'results');
 dirQC = fullfile(dirResults,'QC');
 fnameSubjects = fullfile(dirData,'subjects.xlsx');
 fps = 4.4;
```

## Sequence

| Step | Action and expected output |
|---|---|
| 01 | Initialize paths and output folders. |
| 02 | Discover `.dat` files; creates `data/subjects.xlsx`. Check groups, unique filenames, sampling rates and exclusions. |
| 03 | Compute mean perfusion map and central four regional traces; creates `_ROI.mat` alongside recordings. This is read-only preparation, not interactive ROI editing. |
| 04 | Adjust the circular cranial-window ROI and the temporal selection; inspect detected baseline/stimulation windows. ROI changes save to `_ROI.mat`. |
| 05 | Restrict response epochs to +10–30 s, realign images, crop/resize to 120 × 120, detrend and censor artifacts. Saves `_results_realigned_k120.mat` (imgBl, imgStim) and QC figures. Generates `subjects_rnd.xlsx` and `subjects_rnd.mat`. |
| 06 | After reviewing randomized QC, record decisions in the randomized workbook; merge back using random IDs to produce `subjects_withQC.xlsx`. |
| 07 | Load QC-passed datasets, apply epoch exclusions, cap at five epochs, calculate percentage change maps and smooth them. Saves `results/ratio.mat` and calls missing group summary functions to create heat maps. |

Run the relevant script by its actual filename, e.g. `run(fullfile(pwd,'scripts','02_find_datasets.m'))`, then restore the required variables before the next stage. Do not batch-run all scripts unattended. See the [static review findings](DEPENDENCIES.md#static-review-findings), especially exclusion handling and QC joins, before treating the outputs as final.

## Quantification

For each accepted epoch, the baseline image is the mean from −40 to −10 s and the response image from +10 to +30 s relative to detected onset, after censoring. The relative change is `(imgStim ./ imgBl - 1) * 100`. The summary averages epochs per recording; manuscript-level averaging is first per animal and then per genotype. The missing group helper prevents verification of that last aggregation.

The original script uses the central four grid signals for epoch detection and four quadrants of a circular ROI for later QC. Manual ROI definition is still required; automatic onset selection does not mean the whole workflow is unattended or fully blinded. The separate hypercapnia analysis is not supplied in this snapshot.
