# -*- coding: utf-8 -*-
"""
Created on Mon Jul 28 13:32:05 2025

@author: sgoekce
"""

import seaborn as sns
import pandas as pd
import matplotlib.pyplot as plt
import numpy as np
from scipy.stats import gaussian_kde

# Load the Excel file
file_path = r"C:\Users\sgoekce\Desktop\Volume_Summary_New_filtered_BS.xlsx"
df = pd.read_excel(file_path, sheet_name='Sheet1')

# Extract unique groups
groups = df["Group Name"].unique()

# Define selected groups
selected_groups = groups[:2]  # Modify as needed

# Define zoom intervals
zoom_intervals = [(500, 1000), (500, 1000)]  # Modify as needed

# Define histogram bin edges
bin_edges = np.linspace(0, 80000, 8001)
bin_centers = (bin_edges[:-1] + bin_edges[1:]) / 2

# Storage for histogram and KDE
global_counts = {}
global_bin_edges = {}
zoomed_kde_data = {}

for group in selected_groups:
    group_data = df[df["Group Name"] == group]["Volume"]
    
    # Histogram density
    counts, _ = np.histogram(group_data, bins=bin_edges, density=True)
    global_counts[group] = counts
    global_bin_edges[group] = bin_edges
    zoomed_kde_data[group] = []

# Plotting
fig, axes = plt.subplots(nrows=1, ncols=2, figsize=(12, 5), sharey=True)
hist_colors = ["#0F99B2", "#0000C0"]

for i, (group, zoom_range) in enumerate(zip(selected_groups, zoom_intervals)):
    counts = global_counts[group]
    bin_edges = global_bin_edges[group]
    zoom_min, zoom_max = zoom_range
    zoom_mask = (bin_edges[:-1] >= zoom_min) & (bin_edges[1:] <= zoom_max)
    valid_indices = np.where(zoom_mask)[0]

    if len(valid_indices) > 0:
        # Plot histogram
        axes[i].bar(bin_edges[:-1][valid_indices], counts[valid_indices],
                    width=np.diff(bin_edges)[valid_indices], alpha=0.5,
                    color=hist_colors[i % len(hist_colors)], edgecolor="black", label=group)

        # Zoomed data for KDE
        zoomed_data = df[(df["Group Name"] == group) &
                         (df["Volume"] >= zoom_min) &
                         (df["Volume"] <= zoom_max)]["Volume"]

        if len(zoomed_data) > 1:
            kde = gaussian_kde(zoomed_data, bw_method=0.6)
            kde_density = kde(bin_centers[valid_indices])
            kde_density /= np.trapz(kde_density, bin_centers[valid_indices])  # Normalize area
            kde_density *= np.sum(counts[valid_indices]) / np.sum(kde_density)  # Match histogram height

            axes[i].plot(bin_centers[valid_indices], kde_density,
                         color=hist_colors[i % len(hist_colors)], linewidth=2,
                         label=f"{group} KDE")

            zoomed_kde_data[group] = (bin_centers[valid_indices], kde_density)

    axes[i].set_xlabel("Volume (µm³)")
    axes[i].set_ylabel("Probability Density (µm⁻³)")
    axes[i].set_title(f"Density of {group} (Bin Size = 10 µm³)")
    axes[i].legend()
    axes[i].grid(True)

# Save figure for Illustrator
plt.tight_layout()
plt.savefig(r"C:\Users\sgoekce\Desktop\volume_density_histograms.svg", format='svg')
plt.show()

# Second plot: KDE curves overlay
plt.figure(figsize=(8, 5))
for i, group in enumerate(selected_groups):
    if len(zoomed_kde_data[group]) > 0:
        zoom_x, zoom_y = zoomed_kde_data[group]
        plt.plot(zoom_x, zoom_y, color=hist_colors[i % len(hist_colors)],
                 linewidth=2, label=f"{group} KDE")

plt.xlabel("Volume (µm³)")
plt.ylabel("Kernel Density Estimate (µm⁻³)")
plt.title("Zoomed-in KDE Curves for Selected Groups")
plt.legend()
plt.grid(True)

# Save overlay plot
plt.savefig(r"C:\Users\sgoekce\Desktop\volume_kde_overlay.svg", format='svg')
plt.show()
