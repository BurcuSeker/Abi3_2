# Original helper functions

| File | Purpose |
|---|---|
| [visualize_perfusion_raw.m](visualize_perfusion_raw.m) | Read binary data using external reader, reconstruct perfusion, cache and edit ROIs |
| [analize_detect_perfusion.m](analize_detect_perfusion.m) | Detrend and smooth central regional signals, Otsu threshold and epoch detection |
| [average_stimulation_period_compare.m](average_stimulation_period_compare.m) | Realignment, crop/resize, detrending, censoring and epoch images |
| [axis_merge.m](axis_merge.m) | Combine axes using external `panel` utility |
| [create_spherical_mask.m](create_spherical_mask.m) | Circular mask and quadrants |
| [manage_ROI_editing.m](manage_ROI_editing.m) | Randomized ROI editing and progress tracking |
| [plot_ROI_boxplot.m](plot_ROI_boxplot.m) | ROI-level boxplots |

Original spelling and file contents are preserved. Additional required helpers are listed in [DEPENDENCIES.md](../DEPENDENCIES.md).
