library(tximport)

# Ler tabela de amostras
samples <- read.delim(
  "samples.tsv",
  sep = "\t",
  header = TRUE,
  stringsAsFactors = FALSE
)

# Caminhos para os arquivos quant.sf
files <- file.path(
  "results",
  "salmon",
  samples$sample,
  "quant.sf"
)

names(files) <- samples$sample

# Ler tabela transcript -> gene
tx2gene <- read.delim(
  "reference/tx2gene.tsv",
  sep = "\t",
  header = TRUE,
  stringsAsFactors = FALSE
)

# Importar quantificações do Salmon agregando por gene
txi <- tximport(
  files = files,
  type = "salmon",
  tx2gene = tx2gene,
  ignoreTxVersion = TRUE
)

# Salvar objeto para uso pelo DESeq2
dir.create("results/deseq2", recursive = TRUE, showWarnings = FALSE)

saveRDS(
  txi,
  file = "results/deseq2/txi.rds"
)

