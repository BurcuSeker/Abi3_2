# Processed data

[Return to figure overview](../README.md)

The original CSVs are provided unchanged.

| File | Measurement | Rows |
| --- | --- | ---: |
| [calcium_activity.csv](calcium_activity.csv) | Neuronal ΔF/F₀ | 1,060 |
| [vessel_dynamics.csv](vessel_dynamics.csv) | Vessel diameter (µm) | 1,114 |

Both datasets contain `time_s` (seconds relative to stimulation onset), group means (`*_mean`) and standard errors (`*_SEM`) for `WT`, `APPPS1` and `Abi3KI_APPPS1`, corresponding to Abi3+/+; C57BL/6J, Abi3+/+; APPPS1 and Abi3KI/+; APPPS1, respectively.

These are precomputed genotype-level time courses, not independent animal or neuronal observations. They support reproduction of Figure 7f without recomputing the means or SEM. Individual neuronal traces, individual vascular diameter traces and spontaneous event frequencies are not included in this folder.
