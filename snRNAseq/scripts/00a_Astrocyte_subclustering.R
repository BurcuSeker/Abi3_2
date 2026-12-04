# ==============================================================================
# Astrocyte subclustering for phenotypic differences
# Haass collaboration (APPS1 vs APPS1+Abi3) snRNA-seq
# ==============================================================================
# Requires a high-memory machine (loads the full annotated Seurat object).

# ---- Paths (edit or set env vars) ------------------------------------------
SNRNASEQ_DIR <- Sys.getenv("SNRNASEQ_DIR", unset = ".")   # holds the .rds objects
FIG_DIR      <- file.path(SNRNASEQ_DIR, "Figures")
dir.create(file.path(SNRNASEQ_DIR, "DEGs"), showWarnings = FALSE, recursive = TRUE)
dir.create(FIG_DIR, showWarnings = FALSE, recursive = TRUE)
# -----------------------------------------------------------------------------

library(Seurat)
library(harmony)
library(dplyr)
library(ggplot2)
library(harmony)

# --- 1. Load full annotated object and subset to astrocyte -------------------
seurat_obj <- readRDS(
  file.path(SNRNASEQ_DIR, "Haass_merged_harmony_res0.15_noH4_noClust15_annotated.rds")
)

celltype_col <- "broad_celltype"  # cell type annotation
genotype_col <- "genotype"        # APPS1 vs APPS1+Abi3
sample_col   <- "mouse_id"        # used as the Harmony batch variable

Idents(seurat_obj) <- seurat_obj[[celltype_col]][, 1]
astrocyte <- subset(seurat_obj, idents = "Astrocyte")   # EDIT label if different

message(
  "Astrocyte nuclei: ", ncol(astrocyte),
  " across ", length(unique(astrocyte[[sample_col]][, 1])), " samples"
)

# --- 2. Re-run the standard workflow within the astrocyte subset -------------
astrocyte <- NormalizeData(astrocyte)
astrocyte <- FindVariableFeatures(astrocyte, nfeatures = 2000)
astrocyte <- ScaleData(astrocyte)
astrocyte <- RunPCA(astrocyte, npcs = 30)
astrocyte <- RunHarmony(astrocyte, group.by.vars = sample_col, dims.use = 1:30)
astrocyte <- FindNeighbors(astrocyte, reduction = "harmony", dims = 1:30)
astrocyte <- FindClusters(astrocyte, resolution = 0.1)   # EDIT resolution as needed
astrocyte <- RunUMAP(astrocyte, reduction = "harmony", dims = 1:30)

print(DimPlot(astrocyte, reduction = "umap", group.by = "seurat_clusters",
              label = TRUE, repel = TRUE) +
        ggtitle("Clusters") + NoLegend())

ggsave(file.path(FIG_DIR, "astrocyte_subclusters_umap.pdf"),
       DimPlot(astrocyte, label = TRUE) + ggtitle("astrocyte subclusters"),
       width = 6, height = 5)

ggsave(file.path(FIG_DIR, "astrocyte_by_genotype_umap.pdf"),
       DimPlot(astrocyte, group.by = genotype_col) + ggtitle("astrocyte by genotype"),
       width = 6, height = 5)

# Subcluster composition (proportion of each subcluster within each genotype)
meta <- astrocyte@meta.data
meta$genotype_group <- meta[[genotype_col]]   # pull into a plain, unambiguous column

prop_table <- meta %>%
  dplyr::count(genotype_group, seurat_clusters) %>%
  dplyr::group_by(genotype_group) %>%
  dplyr::mutate(prop = n / sum(n))

print(prop_table)

p_prop <- ggplot(prop_table, aes(x = seurat_clusters, y = prop, fill = genotype_group)) +
  geom_col(position = "dodge") +
  labs(x = "astrocyte subcluster", y = "Proportion of nuclei",
       title = "Subcluster composition by genotype") +
  theme_minimal()

print(p_prop)

# --- 5. Marker genes per subcluster (helps ID which subcluster is DAM-like) --
astrocyte_markers <- FindAllMarkers(astrocyte, only.pos = TRUE, min.pct = 0.25, logfc.threshold = 0.25)
write.csv(astrocyte_markers,
          file.path(SNRNASEQ_DIR, "DEGs/astrocyte_subcluster_markers.csv"),
          row.names = FALSE)

# --- 6. Save the subclustered object -----------------------------------------
saveRDS(astrocyte, file.path(SNRNASEQ_DIR, "astrocyte_subclustered.rds"))
