# Relatório Científico – Pipeline de Análise de RNA-seq

## Resumo

Este projeto implementa um pipeline automatizado para análise de dados de RNA-seq utilizando Snakemake e ferramentas amplamente empregadas em bioinformática. O fluxo realiza download dos dados, controle de qualidade, quantificação da expressão gênica, análise de expressão diferencial e geração de visualizações e análises de enriquecimento funcional.

---

# Objetivos

* Automatizar o processamento de dados de RNA-seq.
* Garantir reprodutibilidade por meio do Snakemake e ambientes Conda.
* Identificar genes diferencialmente expressos entre as condições experimentais.
* Produzir visualizações que auxiliem na interpretação biológica dos resultados.
* Realizar análises de enriquecimento funcional utilizando Gene Ontology (GO) e KEGG.

---

# Metodologia

## 1. Download dos dados

As amostras foram obtidas diretamente do Sequence Read Archive (SRA) utilizando `prefetch` e `fasterq-dump`.

## 2. Controle de qualidade

Os arquivos FASTQ foram avaliados utilizando FastQC e posteriormente resumidos em um relatório único por meio do MultiQC.

## 3. Quantificação de expressão

Foi utilizado o Salmon para pseudoalinhamento e quantificação da abundância dos transcritos.

## 4. Agregação para nível gênico

As estimativas do Salmon foram importadas utilizando o pacote `tximport`, empregando um arquivo `tx2gene` para converter transcritos em genes.

## 5. Expressão diferencial

A análise estatística foi conduzida com o pacote DESeq2 considerando um modelo com fatores experimentais para BPA, dieta e interação entre eles.

## 6. Enriquecimento funcional

Genes diferencialmente expressos foram utilizados em análises de enriquecimento funcional com `clusterProfiler`, incluindo Gene Ontology (GO) e vias KEGG.

---

# Resultados

## PCA

A Análise de Componentes Principais mostrou agrupamento das amostras de acordo com as condições experimentais, indicando que parte importante da variabilidade dos dados está associada aos tratamentos aplicados.

## Heatmap

O heatmap dos genes mais variáveis revelou padrões consistentes de expressão entre grupos de amostras, sugerindo perfis transcricionais distintos.

## Volcano Plot

O volcano plot permitiu visualizar simultaneamente magnitude da alteração de expressão (log2 Fold Change) e significância estatística (-log10 do valor ajustado de p), destacando genes potencialmente diferencialmente expressos.

## MA Plot

O gráfico MA demonstrou a distribuição das mudanças de expressão em função da abundância média dos genes, indicando que a maior parte permanece próxima de log2FoldChange igual a zero enquanto um subconjunto apresenta alterações relevantes.

## Enriquecimento funcional

Foram realizadas análises de enriquecimento para termos de Gene Ontology (GO) e vias KEGG utilizando os genes significativamente diferencialmente expressos, permitindo investigar possíveis processos biológicos e vias moleculares afetadas pelos tratamentos.

---

# Organização do pipeline

O projeto está estruturado em módulos independentes:

* Download das amostras
* Conversão para FASTQ
* Controle de qualidade
* Geração de relatório MultiQC
* Construção do índice do Salmon
* Quantificação da expressão
* Importação via tximport
* Análise diferencial com DESeq2
* Geração de gráficos
* Enriquecimento funcional

Essa modularização facilita manutenção, reutilização e reprodução do fluxo completo.

---

# Reprodutibilidade

Toda a análise é executada por meio do Snakemake, com gerenciamento automático das dependências utilizando ambientes Conda específicos para cada etapa. Dessa forma, o pipeline pode ser reproduzido em diferentes sistemas mantendo consistência entre execuções.

---

# Conclusão

O pipeline desenvolvido fornece uma solução automatizada e reprodutível para análise de RNA-seq, desde a obtenção dos dados até a interpretação biológica dos resultados. A integração entre Salmon, tximport, DESeq2 e clusterProfiler permite identificar alterações de expressão gênica e explorar seu possível impacto funcional, enquanto as visualizações produzidas auxiliam na inspeção da qualidade dos dados e na interpretação dos padrões observados.


## PCA

![PCA](results/deseq2/PCA.png)

## Volcano Plot

![Volcano](results/deseq2/volcano.png)

## Heatmap

![Heatmap](results/deseq2/heatmap.png)

## MA Plot

![MA Plot](results/deseq2/MA.png)
