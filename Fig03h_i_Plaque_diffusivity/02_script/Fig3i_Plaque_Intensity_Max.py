"""Figure 3i: maximum voxel intensity per plaque."""
from analysis_common import *

def main():
    df = load_data()
    p = statistics(df, "Intensity Max", "Fig3i")
    sns.reset_defaults(); sns.set_style("white")
    plt.rcParams.update({"font.family":"sans-serif", "font.sans-serif":["Arial","DejaVu Sans"], "axes.labelsize":26})
    np.random.seed(42)
    fig,ax=plt.subplots(figsize=(8,5))
    sns.boxplot(data=df,x="Subject Name",y="Intensity Max",order=GROUPS,palette=COLORS,width=.6,ax=ax)
    sns.stripplot(data=df,x="Subject Name",y="Intensity Max",order=GROUPS,color="black",size=4,alpha=.6,jitter=True,ax=ax)
    ax.set_xticklabels(LABELS,fontsize=19)
    ax.set(xlabel="",ylabel="Plaque Intensity\n(Intensity Max)")
    ptext="p < 0.0001" if p<.0001 else f"p = {p:.4f}"
    ax.text(.5,df["Intensity Max"].max(),ptext,ha="center",fontsize=18)
    sns.despine(ax=ax); ax.grid(False); ax.tick_params(axis="y",labelsize=24)
    save(fig,"Fig3i")

if __name__ == "__main__": main()
