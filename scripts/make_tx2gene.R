library(rtracklayer)

gtf <- import("reference/genes.gtf")

tx <- gtf[gtf$type == "transcript"]

tx2gene <- data.frame(
  TXNAME = tx$transcript_id,
  GENEID = tx$gene_id,
  stringsAsFactors = FALSE
)

write.table(
  tx2gene,
  file = "reference/tx2gene.tsv",
  sep = "\t",
  quote = FALSE,
  row.names = FALSE,
  col.names = TRUE
)
