# LSCI data

LSCI recordings were acquired using the PeriCam PSI Z system (Perimed, Sweden) at a sampling frequency of 4.4 Hz and exported in Perimed binary data format (.dat) for subsequent MATLAB-based perfusion analysis.

Example recordings are hosted on [OSF](https://doi.org/10.17605/OSF.IO/SYZGA), rather than included in GitHub. The supplied data folder contains no raw recordings or metadata workbook. The OSF file inventory has not been independently verified.

Download the compatible Perimed/PIMsoft binary `.dat` recordings and organize them in group subfolders, for example:

```text
data/
  GroupA/
    mouse01_recording.dat
  GroupB/
    mouse02_recording.dat
```

Names above are examples only. Use actual experimental group names and unique recording filenames. The dataset discovery script derives group labels from the immediate parent directory and creates `subjects.xlsx` with `folder`, `group`, `fnameDat`, `dateAdded`, `fps`, `exclude` and `excludeStimulation`. Acquisition frequency defaults to 4.4 Hz. Verify metadata before proceeding. The final script derives animal IDs from filename prefixes before underscores; ensure those prefixes correctly identify animals.

ROI files and intermediate outputs are written alongside recordings. Work on a local copy. Keep original recordings and metadata unchanged in a separate archive. See [HOW_TO_USE](../HOW_TO_USE.md) and [dependencies](../DEPENDENCIES.md) before running.
