# ==============================================================================
# Microglia subclustering + DAM-like state comparison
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

# --- 1. Load full annotated object and subset to microglia -------------------
seurat_obj <- readRDS(
  file.path(SNRNASEQ_DIR, "Haass_merged_harmony_res0.15_noH4_noClust15_annotated.rds")
)

celltype_col <- "broad_celltype"  # cell type annotation
genotype_col <- "genotype"        # APPS1 vs APPS1+Abi3
sample_col   <- "mouse_id"        # used as the Harmony batch variable

Idents(seurat_obj) <- seurat_obj[[celltype_col]][, 1]
microglia <- subset(seurat_obj, idents = "Microglia")   # EDIT label if different

message(
  "Microglia nuclei: ", ncol(microglia),
  " across ", length(unique(microglia[[sample_col]][, 1])), " samples"
)

# --- 2. Re-run the standard workflow within the microglia subset -------------
microglia <- NormalizeData(microglia)
microglia <- FindVariableFeatures(microglia, nfeatures = 2000)
microglia <- ScaleData(microglia)
microglia <- RunPCA(microglia, npcs = 30)
microglia <- RunHarmony(microglia, group.by.vars = sample_col, dims.use = 1:30)
microglia <- FindNeighbors(microglia, reduction = "harmony", dims = 1:30)
microglia <- FindClusters(microglia, resolution = 0.4)   # EDIT resolution as needed
microglia <- RunUMAP(microglia, reduction = "harmony", dims = 1:30)

print(DimPlot(microglia, reduction = "umap", group.by = "seurat_clusters",
              label = TRUE, repel = TRUE) +
        ggtitle("Clusters") + NoLegend())

ggsave(file.path(FIG_DIR, "microglia_subclusters_umap.pdf"),
       DimPlot(microglia, label = TRUE) + ggtitle("Microglia subclusters"),
       width = 6, height = 5)

ggsave(file.path(FIG_DIR, "microglia_by_genotype_umap.pdf"),
       DimPlot(microglia, group.by = genotype_col) + ggtitle("Microglia by genotype"),
       width = 6, height = 5)

# --- 3. Score DAM vs. homeostatic signatures (Keren-Shaul et al. 2017) -------
dam_genes <- list(DAM = c(
  "Trem2", "Tyrobp", "Apoe", "Cst7", "Itgax", "Clec7a", "Csf1",
  "Ccl6", "Lpl", "Cd9", "Axl", "Igf1", "Spp1", "Gpnmb", "Fabp5"
))
homeostatic_genes <- list(Homeostatic = c(
  "P2ry12", "Cx3cr1", "Tmem119", "Selplg", "Siglech", "Hexb", "Csf1r"
))

microglia <- AddModuleScore(microglia, features = dam_genes, name = "DAM_score")
microglia <- AddModuleScore(microglia, features = homeostatic_genes, name = "Homeostatic_score")

# --- 4. Compare states between genotypes -------------------------------------
ggsave(file.path(FIG_DIR, "microglia_DAM_score_by_genotype.pdf"),
       VlnPlot(microglia, features = "DAM_score1", group.by = genotype_col, pt.size = 0) +
         ggtitle("DAM score by genotype"),
       width = 5, height = 6)

ggsave(file.path(FIG_DIR, "microglia_homeostatic_score_by_genotype.pdf"),
       VlnPlot(microglia, features = "Homeostatic_score1", group.by = genotype_col, pt.size = 0) +
         ggtitle("Homeostatic score by genotype"),
       width = 5, height = 6)

wilcox_result <- wilcox.test(microglia$DAM_score1 ~ microglia[[genotype_col]][, 1])
print(wilcox_result)

# Subcluster composition (proportion of each subcluster within each genotype)
meta <- microglia@meta.data
meta$genotype_group <- meta[[genotype_col]]   # pull into a plain, unambiguous column

prop_table <- meta %>%
  dplyr::count(genotype_group, seurat_clusters) %>%
  dplyr::group_by(genotype_group) %>%
  dplyr::mutate(prop = n / sum(n))

print(prop_table)

p_prop <- ggplot(prop_table, aes(x = seurat_clusters, y = prop, fill = genotype_group)) +
  geom_col(position = "dodge") +
  labs(x = "Microglia subcluster", y = "Proportion of nuclei",
       title = "Subcluster composition by genotype") +
  theme_minimal()

print(p_prop)

# --- 5. Marker genes per subcluster (helps ID which subcluster is DAM-like) --
microglia_markers <- FindAllMarkers(microglia, only.pos = TRUE, min.pct = 0.25, logfc.threshold = 0.25)
write.csv(microglia_markers,
          file.path(SNRNASEQ_DIR, "DEGs/Microglia_subcluster_markers.csv"),
          row.names = FALSE)

# --- 6. Save the subclustered object -----------------------------------------
saveRDS(microglia, file.path(SNRNASEQ_DIR, "Microglia_subclustered.rds"))


# ==============================================================================
# Remove cluster 6 (neuron-contaminated/doublet), re-cluster from scratch,
# and redo DAM/homeostatic + composition comparisons at the mouse level.
# Haass collaboration (APPS1 vs APPS1+Abi3) snRNA-seq
# ==============================================================================

library(Seurat)
library(harmony)
library(dplyr)
library(ggplot2)

sample_col   <- "mouse_id"
genotype_col <- "genotype"

microglia <- readRDS(file.path(SNRNASEQ_DIR, "Microglia_subclustered.rds"))
message("Before removing cluster 6: ", ncol(microglia), " nuclei")
print(table(microglia$seurat_clusters))

# --- 1. Drop cluster 6 -------------------------------------------------------
microglia_clean <- subset(microglia, subset = seurat_clusters != 6)
message("After removing cluster 6: ", ncol(microglia_clean), " nuclei")

# --- 2. Re-run the full workflow from scratch on the cleaned subset ---------
# Not just relabeling -- cluster 6 dominated the original variable-feature
# selection and PC1, so the old embedding is contaminated even after the
# cells themselves are removed. Redoing PCA/Harmony/clustering lets whatever
# real microglial substructure exists actually surface.
microglia_clean <- NormalizeData(microglia_clean)
microglia_clean <- FindVariableFeatures(microglia_clean, nfeatures = 2000)
microglia_clean <- ScaleData(microglia_clean)
microglia_clean <- RunPCA(microglia_clean, npcs = 30)
microglia_clean <- RunHarmony(microglia_clean, group.by.vars = sample_col, dims.use = 1:30)
microglia_clean <- FindNeighbors(microglia_clean, reduction = "harmony", dims = 1:30)
microglia_clean <- FindClusters(microglia_clean, resolution = 0.3)
microglia_clean <- RunUMAP(microglia_clean, reduction = "harmony", dims = 1:30)

message("New cluster sizes after re-clustering:")
print(table(microglia_clean$seurat_clusters))

ggsave(file.path(FIG_DIR, "microglia_clean_subclusters_umap.pdf"),
       DimPlot(microglia_clean, label = TRUE) + ggtitle("Microglia subclusters (cluster 6 removed, re-clustered)"),
       width = 6, height = 5)
ggsave(file.path(FIG_DIR, "microglia_clean_by_genotype_umap.pdf"),
       DimPlot(microglia_clean, group.by = genotype_col) + ggtitle("Microglia (cleaned) by genotype"),
       width = 6, height = 5)

# --- 3. Re-score DAM vs. homeostatic signatures on the cleaned object -------
# Recomputed fresh rather than reused: AddModuleScore's control-gene binning
# depends on the background expression distribution of the object it's run
# on, which changes once cluster 6's cells are removed.
dam_genes <- list(DAM = c(
  "Trem2", "Tyrobp", "Apoe", "Cst7", "Itgax", "Clec7a", "Csf1",
  "Ccl6", "Lpl", "Cd9", "Axl", "Igf1", "Spp1", "Gpnmb", "Fabp5"
))
homeostatic_genes <- list(Homeostatic = c(
  "P2ry12", "Cx3cr1", "Tmem119", "Selplg", "Siglech", "Hexb", "Csf1r"
))
microglia_clean <- AddModuleScore(microglia_clean, features = dam_genes, name = "DAM_score")
microglia_clean <- AddModuleScore(microglia_clean, features = homeostatic_genes, name = "Homeostatic_score")

# --- 4. Mouse-level (not per-nucleus) comparison of DAM/homeostatic scores --
mouse_scores <- microglia_clean@meta.data %>%
  group_by(.data[[sample_col]], .data[[genotype_col]]) %>%
  summarise(mean_DAM_score         = mean(DAM_score1),
            mean_Homeostatic_score = mean(Homeostatic_score1),
            .groups = "drop")
print(mouse_scores)

wilcox_dam   <- wilcox.test(mean_DAM_score ~ .data[[genotype_col]], data = mouse_scores)
wilcox_homeo <- wilcox.test(mean_Homeostatic_score ~ .data[[genotype_col]], data = mouse_scores)
message("DAM score, mouse-level Wilcoxon:")
print(wilcox_dam)
message("Homeostatic score, mouse-level Wilcoxon:")
print(wilcox_homeo)

ggsave(file.path(FIG_DIR, "microglia_clean_DAM_score_by_genotype.pdf"),
       ggplot(mouse_scores, aes(x = .data[[genotype_col]], y = mean_DAM_score)) +
         geom_boxplot(outlier.shape = NA) + geom_jitter(width = 0.1, size = 2) +
         labs(title = "DAM score by genotype (mouse-level means)", x = NULL, y = "Mean DAM score") +
         theme_minimal(),
       width = 4, height = 4)

# --- 5. Subcluster composition as mouse-level average proportions ----------
# Same replicate-structure logic as the score comparison: proportions should
# be computed per mouse first, then averaged across mice within a genotype --
# not pooled across all cells, which again treats nuclei as independent.
meta <- microglia_clean@meta.data
meta$genotype_group <- meta[[genotype_col]]
meta$mouse_group    <- meta[[sample_col]]

prop_by_mouse <- meta %>%
  dplyr::count(mouse_group, genotype_group, seurat_clusters) %>%
  dplyr::group_by(mouse_group) %>%
  dplyr::mutate(prop = n / sum(n)) %>%
  dplyr::ungroup()

prop_summary <- prop_by_mouse %>%
  dplyr::group_by(genotype_group, seurat_clusters) %>%
  dplyr::summarise(mean_prop = mean(prop),
                   se_prop   = sd(prop) / sqrt(n()),
                   .groups = "drop")

p_prop <- ggplot(prop_summary, aes(x = seurat_clusters, y = mean_prop, fill = genotype_group)) +
  geom_col(position = position_dodge(width = 0.9)) +
  geom_errorbar(aes(ymin = mean_prop - se_prop, ymax = mean_prop + se_prop),
                position = position_dodge(width = 0.9), width = 0.2) +
  labs(x = "Microglia subcluster", y = "Mean proportion of nuclei (per mouse)",
       title = "Subcluster composition by genotype (mouse-level, cluster 6 removed)",
       fill = "Genotype") +
  theme_minimal()
ggsave(file.path(FIG_DIR, "microglia_clean_subcluster_composition.pdf"),
       p_prop, width = 6, height = 4)

# --- 6. Sanity-check the new clusters' markers -------------------------------
# Confirms the re-clustering surfaced real microglial biology and not another
# contamination cluster.
markers_clean <- FindAllMarkers(microglia_clean, only.pos = TRUE, min.pct = 0.25, logfc.threshold = 0.25)
write.csv(markers_clean,
          file.path(SNRNASEQ_DIR, "DEGs/Microglia_clean_subcluster_markers.csv"),
          row.names = FALSE)

saveRDS(microglia_clean, file.path(SNRNASEQ_DIR, "Microglia_subclustered_clean.rds"))
