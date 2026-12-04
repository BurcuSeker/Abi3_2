# ==============================================================================
# Re-subcluster astrocytes after dropping contaminated subclusters 4 and 5
# (identified via marker genes + a genome-wide neighbor-purity diagnostic --
# see Revision_doublet_diagnostic.R and Doublet_QC_diagnostic_20260810/).
#
# Cluster 4: neuronal contamination (Grin2a/Cntnap2/Grm1/Camk4/Meg3 markers;
#            14-19% of its cells flagged by the global diagnostic).
# Cluster 5: oligodendrocyte/mito contamination (Mbp/Mobp/mt- markers;
#            worst global neighbor-purity of any astrocyte subcluster).
#
# Reads astrocyte_subclustered.rds (read-only). Writes a NEW file --
# astrocyte_subclustered.rds is NOT modified or overwritten.
# ==============================================================================

# ---- Paths (edit or set env vars) ------------------------------------------
SNRNASEQ_DIR <- Sys.getenv("SNRNASEQ_DIR", unset = ".")   # holds the .rds objects
FIG_DIR      <- file.path(SNRNASEQ_DIR, "Figures")
dir.create(file.path(SNRNASEQ_DIR, "DEGs"), showWarnings = FALSE, recursive = TRUE)
dir.create(FIG_DIR, showWarnings = FALSE, recursive = TRUE)
# -----------------------------------------------------------------------------

suppressMessages({
  library(Seurat)
  library(harmony)
  library(dplyr)
  library(ggplot2)
})

SEURAT_DIR <- SNRNASEQ_DIR

message("Loading original astrocyte subclustered object...")
astro <- readRDS(file.path(SEURAT_DIR, "astrocyte_subclustered.rds"))
message("Original astrocyte nuclei: ", ncol(astro))
print(table(astro$seurat_clusters))

drop_clusters <- c("4", "5")
astro_filt <- subset(astro, subset = !(seurat_clusters %in% drop_clusters))
message("\nDropping clusters ", paste(drop_clusters, collapse = ", "),
        " -- nuclei removed: ", ncol(astro) - ncol(astro_filt))
message("Filtered astrocyte nuclei: ", ncol(astro_filt))
print(table(astro_filt$mouse_id, astro_filt$genotype))

# ── Re-run the identical subclustering workflow used originally ────────────
message("\nRe-running NormalizeData/FindVariableFeatures/ScaleData/RunPCA...")
astro_filt <- NormalizeData(astro_filt, verbose = FALSE)
astro_filt <- FindVariableFeatures(astro_filt, nfeatures = 2000, verbose = FALSE)
astro_filt <- ScaleData(astro_filt, verbose = FALSE)
astro_filt <- RunPCA(astro_filt, npcs = 30, verbose = FALSE)

message("Running Harmony (group.by.vars = mouse_id)...")
astro_filt <- RunHarmony(astro_filt, group.by.vars = "mouse_id", dims.use = 1:30, verbose = FALSE)

message("Clustering + UMAP...")
astro_filt <- FindNeighbors(astro_filt, reduction = "harmony", dims = 1:30, verbose = FALSE)
astro_filt <- FindClusters(astro_filt, resolution = 0.1, verbose = FALSE)
astro_filt <- RunUMAP(astro_filt, reduction = "harmony", dims = 1:30, verbose = FALSE)

message("New subclusters found: ", nlevels(astro_filt$seurat_clusters))
print(table(astro_filt$seurat_clusters))
print(table(astro_filt$seurat_clusters, astro_filt$genotype))

message("\nFinding markers for new subclusters...")
astro_markers <- FindAllMarkers(astro_filt, only.pos = TRUE, min.pct = 0.25, logfc.threshold = 0.25)

OUT_RDS  <- file.path(SEURAT_DIR, "astrocyte_subclustered_filtered_v2.rds")
OUT_MARK <- file.path(SEURAT_DIR, "astrocyte_subcluster_markers_filtered_v2.csv")

saveRDS(astro_filt, OUT_RDS)
write.csv(astro_markers, OUT_MARK, row.names = FALSE)

message("\nSaved NEW filtered object: ", OUT_RDS)
message("Saved NEW markers: ", OUT_MARK)
message("Original astrocyte_subclustered.rds was NOT modified.")

# Quick top-5-marker printout per new cluster for a sanity check
message("\nTop 5 markers per new subcluster:")
top5 <- astro_markers %>% group_by(cluster) %>% slice_max(avg_log2FC, n = 5)
print(as.data.frame(top5[, c("cluster", "gene", "avg_log2FC", "pct.1", "pct.2")]))
