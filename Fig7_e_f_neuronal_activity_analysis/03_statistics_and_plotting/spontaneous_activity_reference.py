"""Reference implementation of the manuscript criteria; not historical code."""
import argparse
from pathlib import Path
import numpy as np
import pandas as pd
from scipy.signal import find_peaks

p = argparse.ArgumentParser(description="Count events in already deconvolved baseline traces (one column per neuron, first column time/frame).")
p.add_argument("input", type=Path)
p.add_argument("--frame-rate", type=float, default=27.87)
p.add_argument("--output", type=Path, default=Path("spontaneous_events.csv"))
a = p.parse_args()
if a.frame_rate <= 0: p.error("Frame rate must be positive")
df = pd.read_csv(a.input)
rows = []
for name in df.columns[1:]:
    x = df[name].to_numpy(dtype=float)
    if len(x) < 2 or not np.isfinite(x).all(): raise ValueError(f"Invalid trace: {name}")
    sd = x.std()
    peaks = find_peaks((x-x.mean())/sd, height=2, width=0.5*a.frame_rate)[0] if sd > 0 else []
    rows.append({"neuron": name, "events": len(peaks), "duration_s": len(x)/a.frame_rate, "events_per_min": len(peaks)*60*a.frame_rate/len(x)})
a.output.parent.mkdir(parents=True, exist_ok=True)
pd.DataFrame(rows).to_csv(a.output,index=False)
