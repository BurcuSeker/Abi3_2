# Statistics and plotting — Figure 4e

## Run the analysis

Use Python 3.11 (the original analysis was performed in Spyder/Anaconda). Install the dependencies listed in `requirements.txt` if needed:

```bash
pip install -r requirements.txt
```

Open `Fig4e_Microglia_plaque_interaction.py` in Spyder and press F5, or execute:

```bash
python Fig4e_Microglia_plaque_interaction.py
```

The script locates the original Excel workbook in `../02_data/` automatically. Results are saved in `output/`.

## Analysis

Within each genotype, values outside Q1 − 1.5 × IQR or Q3 + 1.5 × IQR are excluded first for plaque volume, then for Iba1 intensity sum using the remaining observations. Spearman rank correlations are calculated for the retained paired values. Linear regression lines and bootstrap confidence intervals are used for visualization; they are not Spearman fits.

The original Fisher r-to-z comparison is retained as an approximation for Spearman correlations. The reported p-value assumes independent observations; plaques are nested within mice, and the historical tests do not account for that nesting. Animal identifiers require verification before a mouse-aware analysis. No new exclusions or biological conclusions are introduced.

The original script is archived unchanged in `original_scripts/`. The public version uses relative paths, validation, explicit group order, a fixed plotting seed and saved outputs. The original annotation called squared Spearman rho R²; the revised figure labels rho only and the statistics CSV distinguishes rho² from linear regression R². The Fisher comparison uses the normal survival function to avoid numerical cancellation. Very small p-values may underflow to zero in SciPy; these are not literal zero probabilities.

## Outputs

- `Fig4e.png` and `Fig4e.svg`: reproduced plot (layout and annotation updated).
- `Fig4e_statistics.csv`: correlations before and after exclusions, counts and both squared measures.
- `Fig4e_IQR_thresholds.csv`: sequential filter thresholds and counts.
- `Fig4e_plaque_audit.csv`: original Excel row identifiers and exclusion status.
- `Fig4e_correlation_comparison.csv`: approximate Fisher comparison.
