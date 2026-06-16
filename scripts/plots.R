library(DESeq2)
library(tximport)
library(ggplot2)
library(pheatmap)

# --------------------------
# Ler resultados e amostras
# --------------------------

res <- read.csv(
  "results/deseq2/results_all.csv",
  row.names = 1,
  check.names = FALSE
)

samples <- read.delim(
  "samples.tsv",
  sep = "\t",
  header = TRUE,
  stringsAsFactors = FALSE
)

rownames(samples) <- samples$sample

samples$bpa <- factor(samples$bpa)
samples$diet <- factor(samples$diet)

# --------------------------
# Carregar tximport
# --------------------------

txi <- readRDS("results/deseq2/txi.rds")

dds <- DESeqDataSetFromTximport(
  txi = txi,
  colData = samples,
  design = ~ bpa + diet + bpa:diet
)

# Filtrar genes com baixa contagem
dds <- dds[rowSums(counts(dds)) > 10, ]

# Transformação para visualização
vsd <- vst(dds, blind = TRUE)

# ==========================
# PCA
# ==========================

pcaData <- plotPCA(
  vsd,
  intgroup = c("bpa", "diet"),
  returnData = TRUE
)

percentVar <- round(100 * attr(pcaData, "percentVar"))

p <- ggplot(
  pcaData,
  aes(PC1, PC2, color = bpa, shape = diet)
) +
  geom_point(size = 3) +
  xlab(paste0("PC1: ", percentVar[1], "%")) +
  ylab(paste0("PC2: ", percentVar[2], "%")) +
  theme_bw()

ggsave(
  filename = "results/deseq2/PCA.png",
  plot = p,
  width = 7,
  height = 5
)

# ==========================
# Volcano plot
# ==========================
res$gene <- rownames(res)

top20 <- res[order(abs(res$log2FoldChange), decreasing = TRUE), ]
top20 <- top20[!is.na(top20$log2FoldChange), ]
top20 <- head(top20, 20)

library(ggrepel)

p <- ggplot(res, aes(x = log2FoldChange, y = -log10(padj))) +
  geom_point(alpha = 0.5) +
  geom_text_repel(
    data = top20,
    aes(label = gene),
    size = 3,
    max.overlaps = 20
  ) +
  theme_minimal()

ggsave(
  "results/deseq2/volcano.png",
  p,
  width = 8,
  height = 6
)

# ==========================
# MA plot
# ==========================

png(
  "results/deseq2/MA.png",
  width = 800,
  height = 600
)

plotMA(
  DESeq(dds),
  ylim = c(-5, 5)
)

dev.off()

# ==========================
# Heatmap
# ==========================

res3 <- res[order(res$padj), ]
res3 <- res3[!is.na(res3$padj), ]

n <- min(50, nrow(res3))

topGenes <- rownames(res3)[1:n]

mat <- assay(vsd)[topGenes, ]

pheatmap(
  mat,
  scale = "row",
  filename = "results/deseq2/heatmap.png",
  width = 8,
  height = 10
)
