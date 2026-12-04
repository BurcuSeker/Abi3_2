#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Plot plaque-volume histograms and KDE curves for Supplementary Figure 6.

This shareable adaptation of UltimateCodeforPaper.py uses the verified final-figure
plotting settings and takes input from the repository's data/ folder.

From this directory structure:
    Suppl_Fig6_Plaque_fragmentation/
        02_data/Volume_Summary_New_filtered_BS.xlsx
        03_statistics_and_plotting/plaque_fragmentation_analysis.py
        03_statistics_and_plotting/output/  (created automatically)

Run in Spyder (F5) or from a terminal:
    python 03_statistics_and_plotting/plaque_fragmentation_analysis.py

Optional explicit group selection:
    python 03_statistics_and_plotting/plaque_fragmentation_analysis.py --groups "Group 1" "Group 2"
"""

from pathlib import Path
import argparse
import sys

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy.stats import gaussian_kde


# Based on the plotting settings in the supplied original script.
DEFAULT_FILENAME = "Volume_Summary_New_filtered_BS.xlsx"
DEFAULT_SHEET = "Sheet1"
BIN_MIN = 0.0
BIN_MAX = 80000.0
BIN_WIDTH = 10.0
ZOOM_MIN = 200.0
ZOOM_MAX = 1000.0
KDE_BANDWIDTH = 0.2
COLORS = ("#0F99B2", "#0000C0")


def parse_args():
    parser = argparse.ArgumentParser(
        description="Reproduce the original plaque-volume histogram/KDE visualizations."
    )
    parser.add_argument("--input", type=Path, default=None,
                        help="Excel or CSV input; default is 02_data/Volume_Summary_New_filtered_BS.xlsx")
    parser.add_argument("--sheet", default=DEFAULT_SHEET,
                        help="Excel worksheet name (default: Sheet1)")
    parser.add_argument("--groups", nargs=2, metavar=("GROUP_1", "GROUP_2"),
                        help="Exactly two Group Name values to compare, in display order")
    parser.add_argument("--no-show", action="store_true",
                        help="Save plots without opening interactive plot windows")
    return parser.parse_args()


def load_dataset(filepath: Path, sheet: str) -> pd.DataFrame:
    if not filepath.is_file():
        raise FileNotFoundError(
            f"Input file not found: {filepath}\n"
            "Place the Excel workbook in 02_data/, "
            "or use --input to specify another file."
        )
    if filepath.suffix.lower() in (".xlsx", ".xls"):
        df = pd.read_excel(filepath, sheet_name=sheet)
    elif filepath.suffix.lower() == ".csv":
        df = pd.read_csv(filepath)
    else:
        raise ValueError("Input file must be .xlsx, .xls, or .csv")

    required = ("Group Name", "Volume")
    missing = [c for c in required if c not in df.columns]
    if missing:
        raise ValueError(
            f"Missing column(s): {missing}. Available columns: {list(df.columns)}"
        )

    df = df.loc[:, list(required)].copy()
    df["Volume"] = pd.to_numeric(df["Volume"], errors="coerce")
    df = df[df["Group Name"].notna() & np.isfinite(df["Volume"])].copy()
    if df.empty:
        raise ValueError("No usable numeric plaque volumes were found.")
    return df


def main():
    args = parse_args()
    root = Path(__file__).resolve().parent.parent
    input_path = args.input.expanduser().resolve() if args.input else root / "02_data" / DEFAULT_FILENAME
    results_dir = Path(__file__).resolve().parent / "output"
    results_dir.mkdir(parents=True, exist_ok=True)

    df = load_dataset(input_path, args.sheet)
    available_groups = list(df["Group Name"].drop_duplicates())
    if args.groups:
        groups = list(args.groups)
        missing_groups = [name for name in groups if name not in available_groups]
        if missing_groups:
            raise ValueError(
                f"Group(s) not found: {missing_groups}. Available groups: {available_groups}"
            )
    else:
        if len(available_groups) < 2:
            raise ValueError(
                f"At least two groups are required. Found: {available_groups}"
            )
        # Use explicit manuscript genotype order.
        groups = ["Abi3+/+;APPPS1", "Abi3KI/+;APPPS1"]
        if any(g not in available_groups for g in groups):
            raise ValueError(f"Expected manuscript groups not found: {available_groups}")

    print(f"Input: {input_path}")
    print(f"Groups (in plotting order): {groups}")
    for group in groups:
        print(f"  {group}: {(df['Group Name'] == group).sum()} valid plaque volumes")

    # Original global histogram: width 10 µm³, full range 0-80,000 µm³.
    bin_edges = np.linspace(BIN_MIN, BIN_MAX,
                            int((BIN_MAX - BIN_MIN) / BIN_WIDTH) + 1)
    bin_centers = (bin_edges[:-1] + bin_edges[1:]) / 2
    zoom_mask = ((bin_edges[:-1] >= ZOOM_MIN) &
                 (bin_edges[1:] <= ZOOM_MAX))
    selected_indices = np.flatnonzero(zoom_mask)
    if not len(selected_indices):
        raise ValueError("No histogram bins inside the chosen zoom interval.")

    summary = []
    for group in groups:
        v = df.loc[df["Group Name"] == group, "Volume"].to_numpy()
        full = v[(v >= BIN_MIN) & (v <= BIN_MAX)]
        n = len(full)
        small = int(np.sum((full >= ZOOM_MIN) & (full <= ZOOM_MAX)))
        summary.append({"group":group,"n_valid":len(v),"n_histogram_range":n,
                        "n_below_200":int(np.sum(full < ZOOM_MIN)),
                        "n_200_to_1000_inclusive":small,
                        "percent_200_to_1000_inclusive":100*small/n if n else np.nan,
                        "n_le_1000":int(np.sum(full <= ZOOM_MAX)),
                        "n_gt_1000":int(np.sum(full > ZOOM_MAX))})
    pd.DataFrame(summary).to_csv(results_dir / "volume_distribution_summary.csv", index=False)
    fig_hist, axes = plt.subplots(1, 2, figsize=(12, 5), sharey=True)
    kde_curves = {}
    for i, (group, ax) in enumerate(zip(groups, axes)):
        color = COLORS[i % len(COLORS)]
        group_data = df.loc[df["Group Name"] == group, "Volume"].to_numpy()
        # Match the supplied legacy script's histogram density definition.
        counts, _ = np.histogram(group_data, bins=bin_edges, density=True)
        if not np.isfinite(counts).all():
            raise ValueError(
                f"No volume observations within the histogram range for '{group}'."
            )
        ax.bar(bin_edges[:-1][selected_indices], counts[selected_indices],
               width=np.diff(bin_edges)[selected_indices],
               alpha=0.5, color=color, edgecolor="black", label=group)

        zoomed = group_data[(group_data >= ZOOM_MIN) & (group_data <= ZOOM_MAX)]
        if len(zoomed) > 1 and np.std(zoomed) > 0:
            try:
                kde = gaussian_kde(zoomed, bw_method=KDE_BANDWIDTH)
                kde_density = kde(bin_centers[selected_indices])
                # Retain the original script's KDE scaling so the plotted
                # curves can be visually compared with the earlier output.
                # This is a display normalization, NOT a separate statistical test.
                area = (np.trapezoid if hasattr(np, "trapezoid") else np.trapz)(kde_density, bin_centers[selected_indices])
                if area > 0:
                    kde_density /= area
                    height_sum = kde_density.sum()
                    if height_sum > 0:
                        kde_density *= counts[selected_indices].sum() / height_sum
                        x_kde = bin_centers[selected_indices]
                        kde_curves[group] = (x_kde, kde_density)
                        ax.plot(x_kde, kde_density, color=color, linewidth=2,
                                label=f"{group} KDE")
            except np.linalg.LinAlgError:
                print(f"Warning: KDE could not be fitted for '{group}'.")
        else:
            print(f"Warning: insufficient variation in 200-1000 µm³ for '{group}' KDE.")

        ax.set_xlabel("Volume (µm³)")
        ax.set_ylabel("Probability Density (µm⁻³)")
        ax.set_title(f"Density of {group} (Bin Size = 10 µm³)")
        ax.legend()
        ax.grid(True)

    fig_hist.tight_layout()
    fig_kde, ax_kde = plt.subplots(figsize=(8, 5))
    for i, group in enumerate(groups):
        if group in kde_curves:
            xx, yy = kde_curves[group]
            ax_kde.plot(xx, yy, color=COLORS[i % len(COLORS)],
                        linewidth=2, label=f"{group} KDE")
    ax_kde.set_xlabel("Volume (µm³)")
    ax_kde.set_ylabel("Kernel Density Estimate (µm⁻³)")
    ax_kde.set_title("Zoomed-in KDE Curves for Selected Groups")
    ax_kde.legend()
    ax_kde.grid(True)
    fig_kde.tight_layout()

    for fig, stem in ((fig_hist, "volume_density_histograms"),
                      (fig_kde, "volume_kde_overlay")):
        for suffix in ("svg", "png"):
            destination = results_dir / f"{stem}.{suffix}"
            fig.savefig(destination, dpi=300)
            print(f"Saved: {destination}")

    if args.no_show:
        plt.close(fig_hist)
        plt.close(fig_kde)
    else:
        plt.show()


if __name__ == "__main__":
    try:
        main()
    except (FileNotFoundError, ValueError, KeyError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        sys.exit(1)
