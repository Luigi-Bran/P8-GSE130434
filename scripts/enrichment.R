library(clusterProfiler)
library(org.Rn.eg.db)

# Ler resultados preservando IDs dos genes
res <- read.csv(
  "results/deseq2/results_all.csv",
  row.names = 1
)

# Filtrar genes significativos
sig <- subset(res, !is.na(padj) & padj < 0.05)

genes <- rownames(sig)

# GO enrichment usando IDs Ensembl
ego <- enrichGO(
  gene = genes,
  OrgDb = org.Rn.eg.db,
  keyType = "ENSEMBL",
  ont = "BP"
)

if (!is.null(ego) && nrow(as.data.frame(ego)) > 0) {
  pdf("results/deseq2/GO.pdf")
  print(dotplot(ego))
  dev.off()
} else {
  message("Nenhum termo GO enriquecido encontrado.")
  pdf("results/deseq2/GO.pdf")
  plot.new()
  text(0.5, 0.5, "Nenhum termo GO enriquecido encontrado.")
  dev.off()
}

# Converter Ensembl -> Entrez para KEGG
entrez <- bitr(
  genes,
  fromType = "ENSEMBL",
  toType = "ENTREZID",
  OrgDb = org.Rn.eg.db
)

if (!is.null(entrez) && nrow(entrez) > 0) {
  ekegg <- enrichKEGG(
    gene = entrez$ENTREZID,
    organism = "rno"
  )

  pdf("results/deseq2/KEGG.pdf")
  if (!is.null(ekegg) && nrow(as.data.frame(ekegg)) > 0) {
    print(dotplot(ekegg))
  } else {
    plot.new()
    text(0.5, 0.5, "Nenhuma via KEGG enriquecida encontrada.")
  }
  dev.off()
}
