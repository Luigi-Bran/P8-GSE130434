# Pipeline de Análise de RNA-seq com Snakemake

## Descrição

Este repositório contém um pipeline reprodutível para análise de dados de RNA-seq utilizando **Snakemake**. O fluxo de trabalho automatiza desde a obtenção dos dados até a análise de expressão diferencial e geração de visualizações.

As principais etapas incluem:

* Download dos dados do SRA (`prefetch` e `fasterq-dump`);
* Controle de qualidade com **FastQC**;
* Geração de relatório consolidado com **MultiQC**;
* Indexação do transcriptoma com **Salmon**;
* Quantificação da expressão gênica com **Salmon**;
* Importação das quantificações utilizando **tximport**;
* Análise de expressão diferencial com **DESeq2**;
* Geração de gráficos (**PCA**, **Volcano Plot**, **Heatmap** e **MA Plot**);
* Análise de enriquecimento funcional utilizando **clusterProfiler** (GO e KEGG).

## Estrutura do projeto

```text
.
├── Snakefile
├── README.md
├── RELATORIO.md
├── samples.tsv
├── envs/
├── scripts/
├── reference/
├── results/
└── logs/
```

## Requisitos

* Snakemake
* Conda ou Miniconda
* Git

As dependências em R e demais ferramentas são instaladas automaticamente pelos ambientes Conda definidos em `envs/`.

## Como executar

Clone o repositório:

```bash
git clone https://github.com/Luigi-Bran/P8-GSE130434.git
cd P8-GSE130434
```

Execute o pipeline:

```bash
snakemake --use-conda --cores <NUMERO_DE_CORES>
```

Exemplo:

```bash
snakemake --use-conda --cores 8
```

## Arquivos importantes

* `Snakefile`: definição completa do pipeline.
* `samples.tsv`: informações experimentais das amostras.
* `scripts/`: scripts em R utilizados nas análises.
* `envs/`: ambientes Conda necessários para reprodução.
* `reference/`: arquivos de referência utilizados pelo pipeline.

## Resultados gerados

Ao final da execução, são produzidos arquivos como:

* `results/deseq2/results_all.csv` – resultados da expressão diferencial;
* `results/deseq2/PCA.png` – análise de componentes principais;
* `results/deseq2/volcano.png` – volcano plot;
* `results/deseq2/heatmap.png` – heatmap dos genes selecionados;
* `results/deseq2/MA.png` – gráfico MA;
* `results/deseq2/GO.pdf` – enriquecimento Gene Ontology;
* `results/deseq2/KEGG.pdf` – enriquecimento KEGG;
* `results/fastqc/multiqc_report.html` – relatório MultiQC.

## Dados

Os arquivos brutos de sequenciamento (`FASTQ` e `.sra`) **não estão incluídos** neste repositório e são ignorados pelo Git por meio do `.gitignore`.

## Reprodutibilidade

Todo o pipeline foi desenvolvido para ser executado de forma reprodutível utilizando **Snakemake** e **ambientes Conda**, garantindo que as dependências e versões das ferramentas sejam controladas automaticamente.
