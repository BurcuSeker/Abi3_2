"""Figure 4e: reproduce the original pooled plaque-level analysis."""
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
from scipy import stats

ROOT = Path(__file__).resolve().parent
SOURCE = ROOT.parent / '02_data' / 'Microglia_associated_with_Plaques_plaques_Int_Sum_above1000um3.xlsx'
OUTPUT = ROOT / 'output'
GROUPS = ['APP/PS1_12m old', 'Abi3(het)_APP/PS1_12m old']
LABELS = [r'Abi3$^{+/+}$; APPPS1', r'Abi3$^{KI/+}$; APPPS1']
COLORS = [(15/255,153/255,178/255), (0,0,192/255)]
LINES = ['darkcyan', 'darkblue']


def main():
    OUTPUT.mkdir(exist_ok=True)
    data = pd.read_excel(SOURCE)
    data.columns = data.columns.str.strip()
    required = ['Group', 'Volume', 'Intensity_Sum']
    if not set(required).issubset(data.columns):
        raise ValueError('Missing required columns')
    data['Group'] = data['Group'].str.strip()
    if set(data.Group) != set(GROUPS):
        raise ValueError('Unexpected genotype labels')
    for col in required[1:]:
        data[col] = pd.to_numeric(data[col], errors='raise')
    if not np.isfinite(data[required[1:]].to_numpy()).all():
        raise ValueError('Missing or non-finite measurements')
    if (data.Volume < 1000).any():
        raise ValueError('Plaque volume below the inclusion threshold')
    data.insert(0, 'Excel_row', np.arange(len(data))+2)
    data['Exclusion_status'] = 'included'
    results = []
    bounds = []
    fig, ax = plt.subplots(figsize=(12,8))
    for group, label, color, line in zip(GROUPS, LABELS, COLORS, LINES):
        full = data.loc[data.Group.eq(group)].copy()
        selected = full.copy()
        # Original sequence: volume first, intensity sum second, within genotype.
        for col in ['Volume', 'Intensity_Sum']:
            q1,q3 = selected[col].quantile([.25,.75]); iqr=q3-q1
            lo,hi=q1-1.5*iqr,q3+1.5*iqr
            reject = ~selected[col].between(lo,hi)
            data.loc[selected.index[reject], 'Exclusion_status'] = col + '_IQR'
            bounds.append(dict(Group=group, variable=col, lower=lo, upper=hi, excluded=int(reject.sum())))
            selected=selected.loc[~reject]
        rho,p=stats.spearmanr(selected.Volume, selected.Intensity_Sum)
        rawrho,rawp=stats.spearmanr(full.Volume,full.Intensity_Sum)
        fit=stats.linregress(selected.Volume, selected.Intensity_Sum)
        results.append(dict(Group=group, n_original=len(full), n_included=len(selected), n_excluded=len(full)-len(selected), spearman_rho=rho, spearman_p=p, spearman_rho_squared=rho**2, linear_regression_R_squared=fit.rvalue**2, unfiltered_rho=rawrho, unfiltered_p=rawp))
        sns.regplot(data=selected,x='Volume',y='Intensity_Sum',ax=ax,seed=42,scatter_kws={'color':color,'alpha':.5},line_kws={'color':line,'linewidth':2},label=f'{label} (ρ = {rho:.2f})')
    a,b=results
    z=(np.arctanh(a['spearman_rho'])-np.arctanh(b['spearman_rho']))/np.sqrt(1/(a['n_included']-3)+1/(b['n_included']-3))
    # Approximation used in original script; survival function avoids cancellation.
    comparison=pd.DataFrame([{'method':'Approximate Fisher transformation of Spearman rho; independent plaques assumed','z':z,'p':2*stats.norm.sf(abs(z))}])
    pd.DataFrame(results).to_csv(OUTPUT/'Fig4e_statistics.csv',index=False)
    pd.DataFrame(bounds).to_csv(OUTPUT/'Fig4e_IQR_thresholds.csv',index=False)
    data.to_csv(OUTPUT/'Fig4e_plaque_audit.csv',index=False)
    comparison.to_csv(OUTPUT/'Fig4e_correlation_comparison.csv',index=False)
    ax.set_xlabel('Plaque volume (µm³)',fontsize=20); ax.set_ylabel('Microglial intensity sum (a.u.)',fontsize=20)
    ax.tick_params(labelsize=17); ax.spines[['top','right']].set_visible(False); ax.grid(False); ax.legend(frameon=False,fontsize=15)
    fig.tight_layout(); fig.savefig(OUTPUT/'Fig4e.svg'); fig.savefig(OUTPUT/'Fig4e.png',dpi=300)
    print(pd.DataFrame(results).to_string(index=False)); print(comparison.to_string(index=False))
    plt.show()

if __name__ == '__main__':
    main()
