# Main MATLAB scripts

All seven original files are retained unchanged. See [HOW_TO_USE](../HOW_TO_USE.md) for execution order and caveats.

| Script | Function |
|---|---|
| [01_setup_project.m](01_setup_project.m) | Set paths, 4.4 Hz and output directories |
| [02_find_datasets.m](02_find_datasets.m) | Discover `.dat` files and generate metadata |
| [03_define_ROI_prepare.m](03_define_ROI_prepare.m) | Generate cached perfusion previews and regional traces |
| [04_define_ROI_manually.m](04_define_ROI_manually.m) | Interactive circular spatial ROI and temporal ROI; detect epochs |
| [05_average_epochs.m](05_average_epochs.m) | Process epochs, save response images and assign randomized IDs |
| [06_unblind_QC.m](06_unblind_QC.m) | Merge blinded QC decisions |
| [07_summarize_results.m](07_summarize_results.m) | Calculate percentage change maps, smooth and call group summary helpers |
