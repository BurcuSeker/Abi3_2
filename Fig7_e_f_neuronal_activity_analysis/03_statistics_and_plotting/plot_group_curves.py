#!/usr/bin/env python3
"""Recreate manuscript-style neuronal calcium and vessel diameter time courses.

Run: python 03_statistics_and_plotting/plot_group_curves.py
Reads the checked group-mean/SEM CSVs in ../02_processed_data/.
Writes PNG and SVG into 03_statistics_and_plotting/output/. No user-specific paths or raw-data processing.
"""
from pathlib import Path
import csv
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "02_processed_data"
OUT = Path(__file__).resolve().parent / "output"
OUT.mkdir(parents=True, exist_ok=True)

GROUPS = [
    ("WT", "Abi3+/+; C57BL/6J", "#90BFF9"),
    ("APPPS1", "Abi3+/+; APPPS1", "#0F99B2"),
    ("Abi3KI_APPPS1", "Abi3KI/+; APPPS1", "#0000C0"),
]

def read_data(filename):
    with (DATA / filename).open(newline="", encoding="utf-8") as fh:
        dr = csv.DictReader(fh)
        rows = list(dr)
    return {name: np.array([float(row[name]) for row in rows]) for name in dr.fieldnames}

def plot_traces(ax, data, y_label, *, show_xlabel=True, ylim=None):
    x = data["time_s"]
    for short, label, color in GROUPS:
        mean = data[f"{short}_mean"]
        sem = data[f"{short}_SEM"]
        ax.fill_between(x, mean - sem, mean + sem, color=color, alpha=0.22, linewidth=0)
        ax.plot(x, mean, color=color, lw=1.8, label=label)
    # Stimulus boundaries follow the supplied manuscript panel (0–20 s).
    for t in (0, 20):
        ax.axvline(t, color="#262626", ls=(0, (2, 2)), lw=1.15, zorder=0)
    ax.set_xlim(-10, 30)
    ax.set_xticks([-10, 0, 10, 20, 30])
    ax.set_ylabel(y_label)
    ax.set_xlabel("Time relative to stimulation onset (s)" if show_xlabel else "")
    if not show_xlabel:
        ax.tick_params(axis="x", labelbottom=False)
    if ylim is not None:
        ax.set_ylim(*ylim)
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    ax.tick_params(direction="out")

cal = read_data("calcium_activity.csv")
ves = read_data("vessel_dynamics.csv")

# Two-panel version matching the overall manuscript presentation.
fig, axes = plt.subplots(2, 1, figsize=(6.3, 7.2), sharex=True, gridspec_kw={"hspace": .12})
plot_traces(axes[0], cal, r"Neuronal $\Delta F/F_0$", show_xlabel=False, ylim=(-0.07, 0.60))
plot_traces(axes[1], ves, "Vessel diameter (µm)", ylim=(15, 26))
axes[0].text(-0.10, 1.02, "f", transform=axes[0].transAxes, weight="bold", fontsize=16)
axes[0].legend(loc="upper right", fontsize=7.7, frameon=False)
fig.subplots_adjust(left=.17, right=.97, bottom=.11, top=.95)
for ext in ('png','svg'):
    fig.savefig(OUT / f"neuronal_calcium_and_vessel_diameter.{ext}", dpi=300)
plt.close(fig)

# Separate panels for easy reuse in manuscript figures.
for filename,dat,ylabel,ylim in [
    ("neuronal_calcium_curve", cal, r"Neuronal $\Delta F/F_0$", (-0.07, 0.60)),
    ("vessel_diameter_curve", ves, "Vessel diameter (µm)", (15, 26)),
]:
    fig, ax = plt.subplots(figsize=(6.3, 3.5))
    plot_traces(ax, dat, ylabel, ylim=ylim)
    ax.legend(loc="upper right", fontsize=7.7, frameon=False)
    fig.tight_layout()
    for ext in ('png','svg'):
        fig.savefig(OUT / f"{filename}.{ext}", dpi=300)
    plt.close(fig)
print(f"Recreated calcium curves ({len(cal['time_s'])} points) and vessel curves ({len(ves['time_s'])} points).")
print(f"Saved plots to: {OUT}")
