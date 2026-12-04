# BoundingBoxer — arterial amyloid-β quantification

**ABI3 study | Figure 5c–e | Fiji/ImageJ**

## 1. Analysis principle

BoundingBoxer is a semi-automated Fiji macro for quantifying arterial vascular markers and vessel-associated amyloid-β (Aβ) in multichannel fluorescence microscopy images. Candidate arterial regions are identified from α-smooth muscle actin (αSMA) staining and reviewed manually. A bounding rectangle is generated around each selected artery, within which the combined αSMA and background-corrected CD31 signals are thresholded to define a vascular mask. The positive areas of αSMA, CD31 and Aβ are subsequently measured within this mask.

![BoundingBoxer workflow](../workflow_figures/experimental_workflow.png)

*Illustrative workflow using an experimental microscopy image. The combined vascular mask is defined independently of Aβ. The illustration demonstrates the analysis principle using independently generated masks; it is not native Fiji macro output.*

The combined-signal mask is not a strict intersection of αSMA- and CD31-positive pixels. Measurements represent two-dimensional projected areas rather than volumes or direct three-dimensional molecular colocalization.

## 2. Software and input images

- [Fiji/ImageJ](https://imagej.net/software/fiji/), with the [CLIJ2](https://clij.github.io/clij2/) extension and a compatible OpenCL device.
- Macro: [`BoundingBoxer.ijm`](BoundingBoxer.ijm).
- Multichannel TIFF Z-stacks with correct spatial calibration (XY pixel size and Z spacing).
- Example microscopy data: [OSF dataset](https://doi.org/10.17605/OSF.IO/SYZGA).

The macro uses the following channel positions for segmentation:

| Channel | Marker |
| --- | --- |
| C1 | CD31 |
| C2 | Not used for segmentation |
| C3 | αSMA |
| C4 | Aβ (Methoxy-X04) |

For three-channel images, rearrange the channels in a working copy to match this configuration, including a placeholder C2 if necessary. Verify marker identities and calibration in Fiji before analysis. The macro generates the maximum-intensity projection internally.

## 3. Running BoundingBoxer in Fiji

1. Place copies of the input TIFFs in a new working directory (not in subfolders).
2. Open `BoundingBoxer.ijm` in the Fiji Script Editor, select **ImageJ Macro** as the language and check the CLIJ2 device setting. The supplied macro specifies `NVIDIA GeForce RTX 4060`; adapt the device name in a working copy if required.
3. Click **Run**, select the input directory and enable **Do you want to generate .csv files?**.
4. Enter the segmentation thresholds. The supplied macro uses these defaults on the 8-bit segmentation images:

   | Parameter | Default |
   | --- | ---: |
   | CD31 / combined vascular mask | 18 |
   | αSMA | 35 |
   | Aβ | 20 |

5. Review the αSMA-derived candidate ROIs. In the **Delete this selection?** dialog, uncheck the box to retain a valid arterial region. Reject unwanted structures. If an artery is represented by multiple fragments, use the ROI Manager to combine them, add the combined ROI and remove the original fragments before continuing.
6. The macro generates the vascular and marker-specific masks, saves the ROI sets and exports individual measurement CSVs. Inspect the segmentation overlays and exported measurements before further analysis.

Use consistent image preparation, spatial calibration and threshold settings for comparisons across experimental groups. The macro removes candidate ROIs with measured area below 200 in the active area units.

**File safety:** Run on copies only. The macro moves input TIFFs into a processed-image folder, closes open image windows and may overwrite existing outputs. Use a fresh working directory.

## 4. Output files and area measurements

| Output folder | Contents |
| --- | --- |
| `M1 Processed images/` | Processed input TIFFs relocated by the macro |
| `M1 ROIs/` | Saved ROI sets (`.zip`) for each image |
| `M2 Results/` | Individual measurement CSVs, named after the input images |

Each CSV contains `ROIname`, `Stuff intensity`, `Area`, `IntDen` and `RawIntDen`. The area analysis uses the geometries of the saved segmentation ROIs:

| Saved ROI | Measured area |
| --- | --- |
| `ROI_n` | Combined vascular mask |
| `ROI_n_CD31` | CD31-positive area within the vascular mask |
| `ROI_n_aSMA` | αSMA-positive area within the vascular mask |
| `ROI_n_Abeta` | Aβ-positive area within the vascular mask |

Here `n` is the arterial ROI index, starting at zero. The measurement stage exports each saved ROI across three channels. For area analysis, identify the structure by its saved ROI name **before the appended measurement-channel label** and retain one verified geometric area per ROI. The appended labels do not match the segmentation channel configuration and should not be used to assign marker-specific intensity measurements. If no positive pixels are detected, the corresponding marker ROI is not created; distinguish confirmed absence of signal from missing measurements during data collation.

## 5. Calculation of manuscript measurements (Figure 5c–e)

The individual image CSVs were subsequently collated into an ROI-level dataset, retaining image identifiers, experimental group and arterial ROI number. The final quantities are calculated from the marker-positive areas:

| Panel | Measurement | Calculation |
| --- | --- | --- |
| Fig. 5c | CD31-positive area | CD31 area in µm² |
| Fig. 5d | Relative αSMA area | αSMA-positive area / CD31-positive area |
| Fig. 5e | Relative arterial Aβ area | Aβ-positive area / CD31-positive area |

For measurements exported in pixel², multiply by the product of the calibrated X and Y pixel sizes (µm/pixel) to obtain µm². Do not reconvert areas already expressed in µm². The ratios are dimensionless and require a nonzero CD31 area. They quantify relative marker-positive areas, not the fraction of CD31 pixels colocalized with αSMA or Aβ.

The macro exports image-level measurements; data collation, normalization and statistical analysis are subsequent steps. See [`02_data/`](../02_data/) and [`03_statistics_and_plotting/`](../03_statistics_and_plotting/) for the manuscript analysis files.

The supplied macro is the recovered analysis version; complete reproduction of the historical image-to-figure workflow has not yet been verified.
