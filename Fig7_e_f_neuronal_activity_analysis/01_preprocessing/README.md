# Two-photon calcium imaging preprocessing

[Return to figure overview](../README.md)

## Input

Original two-photon recordings are available through the [OSF data repository](https://doi.org/10.17605/OSF.IO/SYZGA). Imaging was performed at 27.87 Hz (512 × 512 pixels) with GCaMP8m and Texas Red. Verify channel order, frame timing and recording metadata before processing.

## Workflow

1. Apply [NoRMCorre](https://github.com/flatironinstitute/NoRMCorre) motion correction to the recordings. The standalone implementation uses MATLAB; a Python implementation is available in [CaImAn](https://github.com/flatironinstitute/CaImAn).
2. Denoise the corrected recordings using [DeepCAD](https://github.com/cabooster/DeepCAD).
3. Detect neuronal ROIs and extract fluorescence traces using [Suite2p](https://github.com/MouseLand/suite2p). See the [Suite2p documentation](https://suite2p.readthedocs.io/) for installation and output formats.
4. Review the neuronal ROI classification and export frame-aligned fluorescence traces for downstream analysis. Use deconvolved traces for spontaneous event detection, as described in the manuscript.

Install and configure these tools according to their respective documentation; their environments are separate from the downstream plotting requirements. The precise historical software versions, registration settings, denoising model, ROI detection settings and trace export configuration are not supplied. The instructions describe the published methodology, rather than a verified raw-to-final-data executable pipeline. The OSF files have not been independently checked for compatibility.

Continue to the [downstream analysis](../03_statistics_and_plotting/README.md).
