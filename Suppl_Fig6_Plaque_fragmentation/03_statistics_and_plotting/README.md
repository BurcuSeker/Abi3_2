# Volume distribution analysis

Run the main script from the figure folder:

```bash
pip install -r requirements.txt
python 03_statistics_and_plotting/plaque_fragmentation_analysis.py --no-show
```

Alternatively open the main script in Spyder and press F5. It reads the workbook from `02_data/` and saves PNG, SVG and a descriptive CSV to `output/`. The explicit default genotype order is Abi3+/+;APPPS1 (teal), Abi3KI/+;APPPS1 (blue).

| Parameter | Final figure setting |
|---|---|
| Histogram range | 0–80,000 µm³ |
| Bin width | 10 µm³ |
| Displayed interval | 200–1,000 µm³ |
| KDE bandwidth factor | 0.2 |

Histogram density for a bin is count divided by total in-range object count and bin width. The KDE is fitted to observations in the inclusive displayed interval, evaluated at bin centers, and rescaled to match the summed displayed histogram densities. It is not an independently normalized probability distribution. Histogram bins are left-inclusive/right-exclusive except the final global bin; the descriptive interval count includes both endpoints.

`plaque_volume_distribution_original.py` is the unchanged historical `UltimateCodeforPaper.py`, renamed for clarity. It uses a 500–1,000 µm³ display interval, bandwidth 0.6 and local absolute paths, and is retained for provenance rather than execution. The main script is adapted from the supplied portable version with explicit group order, updated paths and descriptive summary export; the final plotting calculations are unchanged.

No hypothesis tests are implemented. The pooled object counts do not establish animal-level replication.

[Return to overview](../README.md)
