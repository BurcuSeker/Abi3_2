# Imaris — plaque-associated microglial signal

## Procedure

1. Open a spatially calibrated multichannel fluorescence Z-stack in Imaris and identify the Methoxy-X04 and Iba1 channels.
2. Create 3D Surfaces from the Methoxy-X04 channel using the segmentation settings described in the manuscript Methods.
3. Select plaque surfaces with volume ≥1,000 µm³.
4. In the surface statistics, export individual object measurements for **Volume** and **Intensity Sum** for the Iba1 channel. Retain the matching surface identifiers and image/sample metadata.
5. Collate the paired measurements for subsequent correlation analysis.

The intensity sum is calculated over voxels inside each plaque surface. A separate Iba1 surface or nuclear segmentation is not required for this measurement. DRAQ5 is not used in the analysis.

![Measurement principle](../workflow_figures/conceptual_workflow.png)

![Representative experimental renderings](../workflow_figures/imaris_workflow.png)

Exact surface creation thresholds, smoothing and acquisition settings should be taken from the manuscript Methods; they have not been independently recovered from these screenshots. The renderings illustrate the method rather than providing a segmentation validation.
