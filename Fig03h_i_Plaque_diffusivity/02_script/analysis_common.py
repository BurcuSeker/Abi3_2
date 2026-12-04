"""Shared input validation and statistics for Figures 3h–i."""
from pathlib import Path
import pandas as pd
import numpy as np
from scipy.stats import ks_2samp, mannwhitneyu
import matplotlib.pyplot as plt
import seaborn as sns

HERE = Path(__file__).resolve().parent
DATA = HERE.parent / "02_data" / "Plaque_diffusivity_combined_data.csv"
OUTPUT = HERE / "output"
GROUPS = ["APP/PS1", "Abi3(het)_APP/PS1"]
LABELS = [r"Abi3$^{+/+}$; APPPS1", r"Abi3$^{KI/+}$; APPPS1"]
COLORS = [(15/255,153/255,178/255), (0,0,192/255)]

def load_data():
    df = pd.read_csv(DATA)
    required = {"Subject Name", "Subject", "ID", "Volume", "Intensity Median", "Intensity Max"}
    if not required.issubset(df.columns):
        raise ValueError(f"Missing columns: {required-set(df.columns)}")
    if set(df["Subject Name"]) != set(GROUPS):
        raise ValueError("Unexpected or missing genotype labels")
    if df[list(required)].isna().any().any():
        raise ValueError("Missing measurements or identifiers")
    if not np.isfinite(df[["Volume", "Intensity Median", "Intensity Max"]]).all().all():
        raise ValueError("Nonfinite measurements")
    if (df["Volume"] < 1000).any():
        raise ValueError("Source dataset contains objects below 1000 µm³")
    if df.duplicated(["Subject Name", "Subject", "ID"]).any():
        raise ValueError("Duplicate plaque identifiers")
    OUTPUT.mkdir(exist_ok=True)
    return df

def statistics(df, metric, panel):
    a,b = [df.loc[df["Subject Name"]==g,metric].to_numpy() for g in GROUPS]
    ks = ks_2samp(a,b)
    mw = mannwhitneyu(a,b,alternative="two-sided")
    result = pd.DataFrame([{"test":"Kolmogorov–Smirnov", "statistic":ks.statistic,"p_value":ks.pvalue},{"test":"Mann–Whitney U (two-sided)","statistic":mw.statistic,"p_value":mw.pvalue}])
    result.insert(0,"metric",metric)
    result["n_control"]=len(a); result["n_variant"]=len(b)
    result.to_csv(OUTPUT / f"{panel}_statistics.csv",index=False)
    print(result.to_string(index=False))
    return mw.pvalue

def save(fig, panel):
    fig.tight_layout()
    fig.savefig(OUTPUT / f"{panel}.svg")
    fig.savefig(OUTPUT / f"{panel}.png", dpi=300)
    plt.show()
