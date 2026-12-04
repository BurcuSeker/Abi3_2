# snRNA-seq analysis: APP vs APP/Abi3 (wt knock-in) mice

Differential expression and pathway analysis of snRNA-seq data (7 mice: 4 `APP_only`, 3 `APP_Abi3_wt_ki`).
Contrast everywhere: **APP_only vs APP_Abi3_wt_ki** (positive log2FC / NES = higher in `APP_only`).

## Layout

```
snRNAseq/
├── README.md
├── scripts/
│   ├── 00_Microglia_subclustering.R            # microglia subclustering, DAM scoring, cluster 6 removal
│   ├── 00a_Astrocyte_subclustering.R           # astrocyte subclustering
│   ├── 00b_Astrocyte_filtered_resubcluster.R   # removes contaminating astrocyte subclusters 4 & 5
│   ├── 01_DESeq2_fgsea_NoMitoGenes.R           # pseudobulk DESeq2 + fgsea, all cell types
│   └── 02_Astrocyte_filtered_DESeq2_fgsea.R    # same DESeq2/fgsea method on the filtered astrocytes
├── DEGs/       # output of 01: <CellType>_allgenes_ranked.csv, <CellType>_sig_DEGs.csv, DEG_summary_by_celltype.csv
└── Pathways/   # output of 01: <CellType>_fgsea_{Hallmark,GOBP,Reactome}_{all,sig}.csv
```

## Analysis workflow

0. **Microglia subclustering** (`00`): microglia are extracted from the annotated object, re-normalized,
   scaled and embedded (Harmony by mouse). Subclusters with neuronal/oligodendrocyte contamination
   (cluster 6) are removed and the cleaned subset is re-clustered (six final subclusters). DAM and
   homeostatic signatures are scored with `AddModuleScore` (Keren-Shaul et al. 2017), giving
   `Microglia_subclustered_clean.rds` (7,027 nuclei).
   Astrocytes are processed the same way (`00a`), then contaminating subclusters 4 & 5
   (oligodendrocyte/mito markers) are removed (`00b`), giving `astrocyte_subclustered_filtered_v2.rds`.
1. **Input objects** (not in this repo, see *Data*): the annotated Seurat object
   `Haass_merged_harmony_res0.15_noH4_noClust15_annotated.rds` (metadata columns `broad_celltype`,
   `mouse_id`, `genotype`), plus the cleaned microglia and filtered astrocyte objects from step 0. `01` and `02` were run on the
   annotated object with 80,929 nuclei (7 mice). A later, optional UMAP cleanup removed 133
   mislabeled/isolated nuclei (80,796 nuclei); it was not applied to the manuscript figures, and the DEG/pathway tables
   here were generated on the 80,929-nucleus object and were not re-run.
2. **Pseudobulk** (`01`): for each cell type, raw counts are summed per mouse. Mice with <10 nuclei in
   that cell type are dropped; a cell type is skipped if either genotype has <3 mice remaining
   (Epithelial was skipped for this reason; `01` also writes `Celltype_inclusion_report.csv`).
   Mitochondrially encoded genes (`^mt-`, 13 genes; `01` writes the list to `mito_genes_excluded.txt`) are removed
   **before** pseudobulking, because %mt is genotype-associated in some cell types and cannot be
   adjusted for reliably with n = 7 mice.
3. **DESeq2** (`~ genotype`), genes kept if ≥10 counts in ≥3 mice. Significant DEGs: adjusted
   p < 0.05 and |log2FC| > 0.25 (`*_sig_DEGs.csv`); the full ranked table is `*_allgenes_ranked.csv`.
4. **fgsea** on the DESeq2 Wald statistic (`stat`) against MSigDB mouse Hallmark, GO:BP and Reactome
   (`msigdbr`), set size 15–500, `nPermSimple = 1000`. `*_all.csv` has every tested pathway,
   `*_sig.csv` has padj < 0.05. `leadingEdge` is comma-separated.

> **Note on astrocytes:** the astrocyte pathway panels in the manuscript come from `02`, which runs on the
> contamination-filtered astrocytes and does not exclude `mt-` genes. Its tables are written by running `02` (the
> `DEGs/` and `Pathways/` folders here hold the output of `01`, i.e. unfiltered astrocytes with `mt-` genes excluded). In that run
> the astrocyte OXPHOS signal is retained (Hallmark OXPHOS NES 1.88, padj 1e-4), i.e. it does not depend on `mt-` genes.

## Reproducing

```bash
export SNRNASEQ_DIR=/path/to/folder/with/the/rds/objects   # outputs are written here too
Rscript scripts/00_Microglia_subclustering.R
Rscript scripts/00a_Astrocyte_subclustering.R
Rscript scripts/00b_Astrocyte_filtered_resubcluster.R
Rscript scripts/01_DESeq2_fgsea_NoMitoGenes.R
Rscript scripts/02_Astrocyte_filtered_DESeq2_fgsea.R
```

Needs substantial RAM (the full object is loaded and `JoinLayers` is applied); we ran it on a cluster node.

## Required packages

R 4.5.2. Versions below are from the cluster R library used for the analysis (Seurat, DESeq2, fgsea match the manuscript Methods).

| Package | Version |
|---|---|
| Seurat | 5.4.0 |
| SeuratObject | 5.3.0 |
| harmony | 2.0.5 |
| dplyr | 1.2.1 |
| tidyr | 1.3.2 |
| ggplot2 | 4.0.3 |
| stringr | 1.6.0 |
| Matrix | 1.7.6 |
| DESeq2 | 1.50.2 |
| fgsea | 1.36.2 |
| msigdbr | not stated in the manuscript Methods (MSigDB Hallmark, GO:BP, Reactome collections) |

## Upstream processing (not included)

QC, Harmony integration (resolution 0.15), cluster removal and cell-type annotation produced the
annotated object used by `00`, `00a` and `01`.

## Data

The input Seurat objects and raw sequencing data are too large for GitHub and are not included in this repository.
