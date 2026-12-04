# ==============================================================================
# Final pseudobulk DESeq2 + fgsea run (manuscript Fig. 2k, Suppl. Fig. 3f). Method: mouse-level
# pseudobulk construction, same DESeq2 design = ~ genotype, same fgsea
# settings/thresholds, same auto-detected cell-type loop), with ONE change:
# mitochondrially-encoded genes (pattern "^mt-", the same pattern used to
# compute percent.mt itself) are dropped from each cell type's count matrix
# BEFORE pseudobulking/DESeq2/fgsea.
#
# Rationale: percent.mt is significantly
# genotype-associated in Microglia/Oligodendrocyte/Meningeal_Fibroblast, and
# a linear %mt covariate is not a stable fix at n=7 mice (r=-0.84 to -0.91
# collinearity with genotype -- results flip depending on raw vs rank
# encoding of the covariate). Excluding the small, known set of mt-encoded
# genes from testing sidesteps that instability entirely: no regression is
# asked to separate two collinear variables, the technical-proxy genes are
# simply not tested. Run across ALL cell types (not just Microglia/
# Oligodendrocyte) to also check whether the OXPHOS pathway signal in
# Astrocyte/Neuron/Vascular_Endothelial depends on these same mt-encoded
# genes or holds via nuclear-encoded OXPHOS genes.
#
# Writes to a NEW directory (Final_DESeq2_NoMitoGenes/) -- Final_DESeq2/ is
# not modified, so both versions remain available for comparison.
# ==============================================================================

library(Seurat)
library(DESeq2)
library(dplyr)
library(tidyr)
library(ggplot2)
library(fgsea)
library(msigdbr)
library(stringr)

out_dir     <- Sys.getenv("SNRNASEQ_DIR", unset = ".")  # folder holding the .rds objects; outputs written here
final_dir   <- file.path(out_dir, "Final_DESeq2_NoMitoGenes")
deg_dir     <- file.path(final_dir, "DEGs")
pathway_dir <- file.path(final_dir, "Pathways")
dir.create(deg_dir,     recursive = TRUE, showWarnings = FALSE)
dir.create(pathway_dir, recursive = TRUE, showWarnings = FALSE)

pdf(file.path(final_dir, "NoMitoGenes_DEG_pathway_plots.pdf"), width = 12, height = 8)

message("Loading main object...")
merged <- readRDS(file.path(out_dir, "Haass_merged_harmony_res0.15_noH4_noClust15_annotated.rds"))
merged <- JoinLayers(merged)

message("Loading cleaned microglia object...")
microglia_clean <- readRDS(file.path(out_dir, "Microglia_subclustered_clean.rds"))

min_cells_per_sample <- 10
min_mice_per_group   <- 3

message("Loading gene sets...")
msig_hallmark <- msigdbr(species = "Mus musculus", collection = "H") %>%
  split(x = .$gene_symbol, f = .$gs_name)
msig_gobp <- msigdbr(species = "Mus musculus", collection = "C5", subcollection = "GO:BP") %>%
  split(x = .$gene_symbol, f = .$gs_name)
msig_reactome <- msigdbr(species = "Mus musculus", collection = "C2", subcollection = "CP:REACTOME") %>%
  split(x = .$gene_symbol, f = .$gs_name)
message("Gene sets loaded.")

all_celltypes <- sort(unique(as.character(merged$broad_celltype)))
message("Cell types detected in dataset: ", paste(all_celltypes, collapse = ", "))

get_cells <- function(ct) {
  if (ct == "Microglia") return(microglia_clean)
  subset(merged, subset = broad_celltype == ct)
}

deg_summary <- data.frame()
inclusion_report <- data.frame()
mito_genes_excluded <- NULL

for (ct in all_celltypes) {

  message("\n", strrep("─", 60))
  message("Processing (mt- genes excluded): ", ct)
  message(strrep("─", 60))

  cells_ct <- get_cells(ct)

  cell_counts <- table(cells_ct$mouse_id)
  message("  Nuclei per mouse:"); print(cell_counts)

  keep_mice <- names(cell_counts)[cell_counts >= min_cells_per_sample]
  dropped   <- setdiff(names(cell_counts), keep_mice)
  if (length(dropped) > 0) {
    message("  Dropping mice with <", min_cells_per_sample, " nuclei: ", paste(dropped, collapse = ", "))
  }
  cells_ct <- subset(cells_ct, subset = mouse_id %in% keep_mice)

  n_per_geno_mice <- cells_ct@meta.data %>% dplyr::distinct(mouse_id, genotype) %>% dplyr::count(genotype)
  message("  Mice per genotype after filtering:"); print(n_per_geno_mice)

  if (nrow(n_per_geno_mice) < 2 || any(n_per_geno_mice$n < min_mice_per_group)) {
    message("  SKIPPING ", ct, " -- fewer than ", min_mice_per_group,
            " mice in a genotype group after filtering (cell-count threshold not met)")
    inclusion_report <- rbind(inclusion_report, data.frame(
      cell_type = ct, status = "skipped",
      reason = paste0("fewer than ", min_mice_per_group, " mice in a genotype group after nuclei filtering"),
      n_mice_per_geno = paste(n_per_geno_mice$genotype, n_per_geno_mice$n, sep = "=", collapse = "; ")
    ))
    next
  }

  # ── Pseudobulk (identical manual sparse-matrix method), mt- genes dropped
  #    from the count matrix BEFORE pseudobulking ──────────────────────────
  raw_counts <- GetAssayData(cells_ct, layer = "counts")
  is_mito <- grepl("^mt-", rownames(raw_counts))
  if (is.null(mito_genes_excluded)) mito_genes_excluded <- sort(rownames(raw_counts)[is_mito])
  raw_counts <- raw_counts[!is_mito, , drop = FALSE]

  mouse_ids  <- factor(cells_ct$mouse_id)
  indicator <- Matrix::sparseMatrix(
    i = seq_along(mouse_ids), j = as.integer(mouse_ids), x = 1,
    dims = c(length(mouse_ids), nlevels(mouse_ids))
  )
  colnames(indicator) <- levels(mouse_ids)
  pb <- as.matrix(raw_counts %*% indicator)

  meta <- cells_ct@meta.data %>% dplyr::distinct(mouse_id, genotype) %>% as.data.frame()
  rownames(meta) <- meta$mouse_id
  meta <- meta[colnames(pb), , drop = FALSE]

  message("  Pseudobulk samples:"); print(meta)

  # ── DESeq2, design = ~ genotype (identical to the version of this script without the mt- gene filter) ────────
  keep_genes_de <- rowSums(pb) > 0
  pb_de <- pb[keep_genes_de, ]

  dds <- DESeqDataSetFromMatrix(countData = round(pb_de), colData = meta, design = ~ genotype)
  keep_genes_disp <- rowSums(counts(dds) >= 10) >= min_mice_per_group
  dds <- dds[keep_genes_disp, ]
  message("  Genes retained after low-count filter (mt- genes pre-excluded): ", nrow(dds))

  dds <- DESeq(dds)
  res <- results(dds, contrast = c("genotype", "APP_only", "APP_Abi3_wt_ki"))

  degs <- as.data.frame(res) %>%
    mutate(gene = rownames(res), cell_type = ct) %>%
    arrange(padj)

  degs_sig <- degs %>% filter(!is.na(padj), padj < 0.05, abs(log2FoldChange) > 0.25)
  n_up   <- sum(degs_sig$log2FoldChange > 0)
  n_down <- sum(degs_sig$log2FoldChange < 0)
  message("  Significant DEGs -- Up: ", n_up, " | Down: ", n_down)

  write.csv(degs,     file.path(deg_dir, paste0(ct, "_allgenes_ranked.csv")), row.names = FALSE)
  write.csv(degs_sig, file.path(deg_dir, paste0(ct, "_sig_DEGs.csv")),        row.names = FALSE)

  deg_summary <- rbind(deg_summary, data.frame(
    cell_type = ct, n_up = n_up, n_down = n_down, n_total = n_up + n_down,
    n_mice = sum(n_per_geno_mice$n)
  ))

  inclusion_report <- rbind(inclusion_report, data.frame(
    cell_type = ct, status = "included", reason = "passed filtering",
    n_mice_per_geno = paste(n_per_geno_mice$genotype, n_per_geno_mice$n, sep = "=", collapse = "; ")
  ))

  # ── fgsea, ranked on the DESeq2 Wald statistic (mt- genes already absent) ──
  message("  Running fgsea...")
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

    message("    ", gs_name, " -- ", nrow(fgsea_res_out), " pathways tested, ",
            nrow(fgsea_sig), " significant")

    write.csv(fgsea_res_out, file.path(pathway_dir, paste0(ct, "_fgsea_", gs_name, "_all.csv")), row.names = FALSE)
    write.csv(fgsea_sig,     file.path(pathway_dir, paste0(ct, "_fgsea_", gs_name, "_sig.csv")), row.names = FALSE)

    if (nrow(fgsea_sig) > 0) {
      top_paths <- fgsea_sig %>%
        slice_max(abs(NES), n = 20) %>%
        mutate(pathway = str_trunc(pathway, 50),
               direction = ifelse(NES > 0, "Up in APP_only", "Up in APP_Abi3"))

      p <- ggplot(top_paths, aes(x = NES, y = reorder(pathway, NES), fill = direction)) +
        geom_col() +
        scale_fill_manual(values = c("Up in APP_only" = "#4393c3", "Up in APP_Abi3" = "#d6604d")) +
        labs(title = paste0(ct, " — ", gs_name, " (mt- genes excluded)"),
             subtitle = "APP_only vs APP_Abi3_wt_ki | pseudobulk DESeq2, mitochondrially-encoded genes excluded",
             x = "Normalized Enrichment Score (NES)", y = NULL, fill = NULL) +
        theme_classic() + theme(axis.text.y = element_text(size = 8))
      print(p)
    }
  }
}

message("\nMitochondrially-encoded genes excluded from testing (n=", length(mito_genes_excluded), "): ",
        paste(mito_genes_excluded, collapse = ", "))
writeLines(mito_genes_excluded, file.path(final_dir, "mito_genes_excluded.txt"))

message("\nGenerating DEG summary...")
if (nrow(deg_summary) > 0) {
  print(deg_summary)
  write.csv(deg_summary, file.path(deg_dir, "DEG_summary_by_celltype.csv"), row.names = FALSE)
}

dev.off()

message("\nCell type inclusion/exclusion report:")
print(inclusion_report)
write.csv(inclusion_report, file.path(final_dir, "Celltype_inclusion_report.csv"), row.names = FALSE)

message("\nDone! Outputs saved to: ", final_dir)

# ══════════════════════════════════════════════════════════════════════════
# Quick before/after comparison against the original Final_DESeq2 run
# ══════════════════════════════════════════════════════════════════════════
message("\n", strrep("=", 60))
message("BEFORE (Final_DESeq2, mt- genes included) vs AFTER (mt- genes excluded)")
message(strrep("=", 60))

orig_file <- file.path(out_dir, "Final_DESeq2", "DEGs", "DEG_summary_by_celltype.csv")
# Optional: only runs if the mt- genes-included version of this analysis (same script without the
# mt- filter) was run first. Not required to reproduce the main results.
if (file.exists(orig_file)) {
orig_summary <- read.csv(orig_file)
new_summary  <- read.csv(file.path(deg_dir, "DEG_summary_by_celltype.csv"))
comparison <- merge(orig_summary, new_summary, by = "cell_type", suffixes = c("_before", "_after"), all = TRUE)
print(comparison[, c("cell_type", "n_up_before", "n_down_before", "n_total_before",
                      "n_up_after", "n_down_after", "n_total_after")])
write.csv(comparison, file.path(final_dir, "DEG_summary_before_after_comparison.csv"), row.names = FALSE)
}
