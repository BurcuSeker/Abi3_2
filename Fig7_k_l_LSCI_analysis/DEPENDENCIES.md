# Dependencies and verification status

The MATLAB source files supplied with this repository are an archived workflow, not a fully self-contained installation. MATLAB and the external functions below must be available on the MATLAB path. The original implementation of missing scientific helpers should be recovered rather than substituted without validation.

## MATLAB environment

The manuscript reports R2016b; the prior README reports R2023a. No release compatibility has been independently tested. The code includes `xline` and other features that may require later releases. Image Processing Toolbox (registration, ROI, resizing, Otsu thresholding) and Statistics and Machine Learning Toolbox (e.g. `tabulate`, `grp2idx`, `boxplot`) are used. Signal Processing Toolbox may be required by the unavailable filter implementation.

## External and missing functions

| Function | Role / source |
|---|---|
| `PIMSoftBinary`, `calcPerfusion` | Perimed/PIMsoft binary reader and perfusion reconstruction; original PIMSoftBinaryMatlab tools referenced in comments; distribution not verified |
| `blockAverageDownscale` | Regional downsampling |
| `remove_trend_using_filter` | Drift correction; 0.004 Hz cutoff reported in Methods, not verifiable from supplied code |
| `smooth_moving_average`, `find_positive_vector_segments`, `average_epochs` | Temporal smoothing, epoch identification and means |
| `compare_intervals` | Compare original and restricted stimulation intervals |
| `grand_means`, `montage_3D_to_2D`, `plot_grand_means` | Group averaging and map display |
| `draw_rectangles`, `axis_border` | Plot annotations and formatting |
| `glob` | Recursive file discovery; implementation not supplied |
| `export_fig` | External figure export utility; [project](https://github.com/altmany/export_fig) |
| `panel` | External figure layout utility; original comments mention panel 2.12 |

Check availability using `which functionName -all` in MATLAB. Do not infer the filter, binary format or animal weighting from function names alone. No replacement implementations are included.

## Static review findings

- `clearvars -except` in scripts 02, 03 and 06 removes path variables needed later. Restore them from the project root without clearing other variables; see the run guide.
- `03_define_ROI_prepare.m` calls `waitfor` on the empty handle returned in read-only mode; execution behavior needs checking.
- `04_define_ROI_manually.m` rewrites Windows paths to `/Volumes/`; verify paths on your platform.
- `05_average_epochs.m` builds the QC montage from the last `haT(end)` rather than an explicitly accumulated array of axes; check QC completeness. Random IDs are not seeded; preserve the generated mapping files.
- `06_unblind_QC.m` joins QC columns that also exist in the original table; inspect resulting column names and confirm the intended exclusions are used.
- `07_summarize_results.m` removes every row with a non-NaN `exclude` value (including zero), while step 05 excludes only `1`. It also applies epoch exclusions again, potentially duplicating earlier exclusions. Inspect actual QC tables and epoch indices before use.
- The final summary calls `grand_means`; the precise treatment of repeated recordings per animal cannot be verified. The visible summary uses percentage-change maps and Gaussian smoothing (sigma 3 pixels). The supplied code does not establish a dedicated CO₂ workflow or all final figure statistics.
- `analize_detect_perfusion.m` uses central regional signals, a five-sample smoothing call, Otsu thresholding and an additional fixed-frame baseline comparison. Final baseline windows are sampling-rate dependent. Detection is based on perfusion response, not recorded stimulus onset.

These are review observations, not corrections to the original code. Full numerical reproduction has not been tested; OSF contents and MATLAB execution were not verified. Before public release, confirm permission to distribute collaborator-developed code; no new license has been assigned.
