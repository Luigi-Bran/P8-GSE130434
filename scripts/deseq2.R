library(DESeq2)

txi <- readRDS("results/deseq2/txi.rds")

samples <- read.delim(
  "samples.tsv",
  sep = "\t",
  header = TRUE,
  stringsAsFactors = FALSE
)

rownames(samples) <- samples$sample

samples$bpa <- factor(samples$bpa)
samples$diet <- factor(samples$diet)

dds <- DESeqDataSetFromTximport(
  txi = txi,
  colData = samples,
  design = ~ bpa + diet + bpa:diet
)

dds <- DESeq(dds)

res <- results(dds)

write.csv(
  as.data.frame(res),
  file = "results/deseq2/results_all.csv"
)
# Top 20 genes por |log2FoldChange|
res_df <- as.data.frame(res)
res_df$gene <- rownames(res_df)

top20 <- res_df[order(abs(res_df$log2FoldChange), decreasing = TRUE), ]
top20 <- top20[!is.na(top20$log2FoldChange), ]
top20 <- head(top20, 20)

write.csv(
  top20,
  "results/deseq2/top20_genes.csv",
  row.names = FALSE
)
n_de <- sum(res_df$padj < 0.05, na.rm = TRUE)

writeLines(
  paste("Genes diferencialmente expressos (padj < 0.05):", n_de),
  "results/deseq2/summary.txt"
)

