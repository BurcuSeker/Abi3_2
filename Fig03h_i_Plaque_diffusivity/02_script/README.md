# Statistical analysis and plotting — Figures 3h–i

The scripts read the unchanged [Imaris-derived dataset](../02_data/Plaque_diffusivity_combined_data.csv) and reproduce the plaque-level analysis. No intensity normalization or additional volume filtering is applied. The source data must contain only plaques ≥1,000 µm³.

## Run the analysis

Use Python 3 (e.g. Spyder/Anaconda). Install the dependencies in `requirements.txt` in your chosen environment. From this folder, run:

```bash
python -m pip install -r requirements.txt
python Fig3h_Plaque_Intensity_Median.py
python Fig3i_Plaque_Intensity_Max.py
```

Alternatively, open each script in Spyder and press F5. Keep `analysis_common.py` alongside the scripts. The CSV is located relative to the script directory; no personal paths are required. Figures (PNG, SVG) and statistical tables are written to `output/`.

## Analysis

- Fig. 3h: 30-bin density histogram per genotype and kernel density estimation of median voxel intensity. Bin ranges are determined separately for each genotype, as in the original code.
- Fig. 3i: boxplot and jittered individual plaque values for maximum voxel intensity; fixed random seed for reproducibility.
- Both: two-sample Kolmogorov–Smirnov and two-sided Mann–Whitney U tests on pooled plaque values. These tests do not account for clustering within animals; subject identifiers have not been confirmed to identify individual mice.

The original scripts are preserved in `original_scripts/` for provenance. Portable versions correct the genotype labels to match the supplied CSV, always reload data, fix plotting order and use relative paths. Font fallback and minor layout changes may affect appearance. Exact agreement with the published panels has not yet been checked.
