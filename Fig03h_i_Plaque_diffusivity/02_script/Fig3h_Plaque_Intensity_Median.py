"""Figure 3h: distribution of median voxel intensities per plaque."""
from analysis_common import *

def main():
    df = load_data()
    statistics(df, "Intensity Median", "Fig3h")
    sns.reset_defaults(); sns.set_style("white")
    plt.rcParams.update({"font.family":"sans-serif", "font.sans-serif":["Calibri","DejaVu Sans"], "axes.labelsize":30})
    fig,ax=plt.subplots(figsize=(8,5))
    # Preserve the historical 30-bin, per-genotype histogram and KDE.
    for group,color,label in zip(GROUPS,COLORS,LABELS):
        sns.histplot(df.loc[df["Subject Name"]==group,"Intensity Median"], bins=30,kde=True,stat="density",alpha=.6,color=color,label=label,ax=ax)
    ax.set(xlabel="Plaque Intensity (Median)",ylabel="Probability Density")
    sns.despine(ax=ax); ax.grid(False); ax.tick_params(labelsize=22)
    handles=[plt.Line2D([0],[0],marker="o",color=c,label=l,markersize=8,linestyle="None") for c,l in zip(COLORS,LABELS)]
    ax.legend(handles=handles,loc="upper right",frameon=False,fontsize=16)
    save(fig,"Fig3h")

if __name__ == "__main__": main()
