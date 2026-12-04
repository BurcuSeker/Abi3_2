# ==============================================================================
# Astrocyte-only DESeq2 pseudobulk + fgsea, re-run on the filtered population
# (contaminated subclusters 4 & 5 dropped -- see Astrocyte_filtered_resubcluster.R).
#
# Mirrors the method in 01_DESeq2_fgsea_NoMitoGenes.R exactly (same pseudobulk
# construction, same DESeq2 design/contrast, same fgsea collections/params)
# but scoped to just Astrocyte, on the cleaned cell population.
#
# Reads astrocyte_subclustered_filtered_v2.rds (read-only). Writes to a NEW
# directory -- the main-run output directory is untouched.
# ==============================================================================

# ---- Paths (edit or set env vars) ------------------------------------------
SNRNASEQ_DIR <- Sys.getenv("SNRNASEQ_DIR", unset = ".")   # holds the .rds objects
FIG_DIR      <- file.path(SNRNASEQ_DIR, "Figures")
dir.create(file.path(SNRNASEQ_DIR, "DEGs"), showWarnings = FALSE, recursive = TRUE)
dir.create(FIG_DIR, showWarnings = FALSE, recursive = TRUE)
# -----------------------------------------------------------------------------

suppressMessages({
  library(Seurat)
  library(DESeq2)
  library(dplyr)
  library(tidyr)
  library(fgsea)
  library(msigdbr)
  library(stringr)
})

SEURAT_DIR  <- SNRNASEQ_DIR
OUT_DIR     <- file.path(SEURAT_DIR, "Final_DESeq2_AstrocyteFiltered")
DEG_DIR     <- file.path(OUT_DIR, "DEGs")
PATHWAY_DIR <- file.path(OUT_DIR, "Pathways")
dir.create(DEG_DIR, recursive = TRUE, showWarnings = FALSE)
dir.create(PATHWAY_DIR, recursive = TRUE, showWarnings = FALSE)

min_mice_per_group <- 3

message("Loading filtered astrocyte object...")
astro <- readRDS(file.path(SEURAT_DIR, "astrocyte_subclustered_filtered_v2.rds"))
message("Filtered astrocyte nuclei: ", ncol(astro))

n_per_geno_mice <- astro@meta.data %>% dplyr::distinct(mouse_id, genotype) %>% dplyr::count(genotype)
message("Mice per genotype:"); print(n_per_geno_mice)
stopifnot(nrow(n_per_geno_mice) == 2, all(n_per_geno_mice$n >= min_mice_per_group))

message("Loading gene sets...")
msig_hallmark <- msigdbr(species = "Mus musculus", collection = "H") %>%
  split(x = .$gene_symbol, f = .$gs_name)
msig_gobp <- msigdbr(species = "Mus musculus", collection = "C5", subcollection = "GO:BP") %>%
  split(x = .$gene_symbol, f = .$gs_name)
msig_reactome <- msigdbr(species = "Mus musculus", collection = "C2", subcollection = "CP:REACTOME") %>%
  split(x = .$gene_symbol, f = .$gs_name)
message("Gene sets loaded.")

# ── Pseudobulk (identical manual sparse-matrix method) ──────────────────────
raw_counts <- GetAssayData(astro, layer = "counts")
mouse_ids  <- factor(astro$mouse_id)
indicator  <- Matrix::sparseMatrix(
  i = seq_along(mouse_ids), j = as.integer(mouse_ids), x = 1,
  dims = c(length(mouse_ids), nlevels(mouse_ids))
)
colnames(indicator) <- levels(mouse_ids)
pb <- as.matrix(raw_counts %*% indicator)

meta <- astro@meta.data %>% dplyr::distinct(mouse_id, genotype) %>% as.data.frame()
rownames(meta) <- meta$mouse_id
meta <- meta[colnames(pb), , drop = FALSE]
message("Pseudobulk samples:"); print(meta)

# ── DESeq2 ───────────────────────────────────────────────────────────────────
keep_genes_de <- rowSums(pb) > 0
pb_de <- pb[keep_genes_de, ]

dds <- DESeqDataSetFromMatrix(countData = round(pb_de), colData = meta, design = ~ genotype)
keep_genes_disp <- rowSums(counts(dds) >= 10) >= min_mice_per_group
dds <- dds[keep_genes_disp, ]
message("Genes retained after low-count filter: ", nrow(dds))

dds <- DESeq(dds)
res <- results(dds, contrast = c("genotype", "APP_only", "APP_Abi3_wt_ki"))

degs <- as.data.frame(res) %>%
  mutate(gene = rownames(res), cell_type = "Astrocyte") %>%
  arrange(padj)

degs_sig <- degs %>% filter(!is.na(padj), padj < 0.05, abs(log2FoldChange) > 0.25)
n_up   <- sum(degs_sig$log2FoldChange > 0)
n_down <- sum(degs_sig$log2FoldChange < 0)
message("Significant DEGs (filtered) -- Up: ", n_up, " | Down: ", n_down)
print(degs_sig %>% select(gene, log2FoldChange, padj))

write.csv(degs,     file.path(DEG_DIR, "Astrocyte_allgenes_ranked.csv"), row.names = FALSE)
write.csv(degs_sig, file.path(DEG_DIR, "Astrocyte_sig_DEGs.csv"),        row.names = FALSE)

# ── fgsea, ranked on the DESeq2 Wald statistic ──────────────────────────────
message("Running fgsea...")
ranked <- degs %>% filter(!is.na(stat)) %>% arrange(desc(stat))
gene_ranks <- setNames(ranked$stat, ranked$gene)

for (gs_name in c("Hallmark", "GOBP", "Reactome")) {
  gene_sets <- switch(gs_name, "Hallmark" = msig_hallmark, "GOBP" = msig_gobp, "Reactome" = msig_reactome)

  fgsea_res <- fgsea(pathways = gene_sets, stats = gene_ranks, minSize = 15, maxSize = 500, nPermSimple = 1000)
  fgsea_res_out <- fgsea_res %>%
    arrange(padj) %>%
    mutate(leadingEdge = sapply(leadingEdge, paste, collapse = ", ")) %>%
    as.data.frame()
  fgsea_sig <- fgsea_res_out %>% filter(padj < 0.05)

  message("  ", gs_name, " -- ", nrow(fgsea_res_out), " pathways tested, ", nrow(fgsea_sig), " significant")

  write.csv(fgsea_res_out, file.path(PATHWAY_DIR, paste0("Astrocyte_fgsea_", gs_name, "_all.csv")), row.names = FALSE)
  write.csv(fgsea_sig,     file.path(PATHWAY_DIR, paste0("Astrocyte_fgsea_", gs_name, "_sig.csv")), row.names = FALSE)
}

message("\nDone. Filtered Astrocyte DESeq2/fgsea outputs written to: ", OUT_DIR)
message("Original Final_DESeq2/ outputs were NOT modified.")
