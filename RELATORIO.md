# Relatório de Análise de RNA-seq

## Introdução

O bisfenol A (BPA) é um composto amplamente utilizado na fabricação de plásticos policarbonatos e resinas epóxi e é conhecido por atuar como um desregulador endócrino. Diversos estudos demonstram que a exposição ao BPA pode alterar processos fisiológicos importantes, incluindo metabolismo, reprodução e regulação gênica.

Neste trabalho foi analisado um conjunto de dados de RNA-seq proveniente do estudo publicado por Wang *et al.* (2020), cujo objetivo foi investigar os efeitos da exposição ao BPA e da dieta sobre a expressão gênica em **Rattus norvegicus**. Para isso, foi desenvolvido um pipeline reprodutível utilizando Snakemake, permitindo automatizar todas as etapas da análise transcriptômica.

O objetivo principal foi identificar genes diferencialmente expressos e processos biológicos potencialmente afetados pelos tratamentos experimentais, utilizando ferramentas modernas de bioinformática e análise estatística.

---

# Materiais e Métodos

## Dataset

O conjunto de dados corresponde a amostras de **Rattus norvegicus** obtidas por RNA-seq, envolvendo diferentes condições experimentais relacionadas à exposição ao BPA e à dieta.

Foram analisadas 12 amostras experimentais (SRR8984486–SRR8984497), organizadas conforme o arquivo `samples.tsv`.

## Pipeline computacional

O pipeline foi implementado em **Snakemake** e incluiu as seguintes etapas:

1. Download dos dados utilizando `prefetch` e `fasterq-dump`;
2. Controle de qualidade com **FastQC**;
3. Consolidação dos relatórios utilizando **MultiQC**;
4. Indexação do transcriptoma com **Salmon**;
5. Quantificação da expressão utilizando **Salmon**;
6. Importação das abundâncias por meio do **tximport**;
7. Análise de expressão diferencial utilizando **DESeq2**;
8. Construção de gráficos exploratórios (PCA, Volcano Plot, MA Plot e Heatmap);
9. Enriquecimento funcional utilizando **clusterProfiler** para Gene Ontology (GO) e KEGG.

## Modelo estatístico

A análise de expressão diferencial foi realizada utilizando o pacote **DESeq2**, empregando o seguinte desenho experimental:

```r
design = ~ bpa + diet + bpa:diet
```

Foram considerados genes diferencialmente expressos aqueles com **p-valor ajustado (`padj`) inferior a 0,05**.

---

# Resultados

## Controle de qualidade

As análises realizadas pelo FastQC e resumidas pelo MultiQC indicaram boa qualidade geral das leituras de sequenciamento. Não foram observados problemas críticos que justificassem a realização de trimming, permitindo prosseguir diretamente para a etapa de quantificação.

## Quantificação da expressão

A quantificação foi realizada utilizando Salmon em modo de pseudoalinhamento contra o transcriptoma de referência de *Rattus norvegicus*.

As taxas de mapeamento variaram entre **84,35% e 89,54%**, apresentando média aproximada de **87,4%**, indicando excelente qualidade do alinhamento e adequada correspondência das leituras com o transcriptoma de referência.

## Expressão diferencial

A análise com DESeq2 identificou **372 genes diferencialmente expressos** (`padj < 0,05`).

Os genes com maior magnitude de alteração encontram-se listados no arquivo `results/deseq2/top20_genes.csv`.

## Análise de Componentes Principais (PCA)

O PCA foi utilizado para visualizar a similaridade entre as amostras e possíveis agrupamentos decorrentes das condições experimentais.

![PCA](results/deseq2/PCA.png)

**Sugestão para apresentação:** descrever se as amostras se agrupam conforme a exposição ao BPA, dieta ou interação entre ambos.

## Volcano Plot

O Volcano Plot resume simultaneamente a magnitude das alterações de expressão e sua significância estatística.

![Volcano Plot](results/deseq2/volcano.png)

Genes localizados nas regiões extremas representam aqueles com maior alteração de expressão e maior evidência estatística de diferencialidade.

## Heatmap

O Heatmap apresenta o padrão de expressão dos principais genes diferencialmente expressos entre as amostras.

![Heatmap](results/deseq2/heatmap.png)

A figura permite visualizar agrupamentos de genes e amostras com perfis de expressão semelhantes.

## MA Plot

O gráfico MA representa a relação entre abundância média e alteração de expressão para todos os genes analisados.

![MA Plot](results/deseq2/MA.png)

## Enriquecimento funcional

### Gene Ontology (GO)

A análise de enriquecimento identificou processos biológicos associados principalmente à:

* Regulação da expressão gênica circadiana;
* Regulação do ritmo circadiano;
* Metabolismo de corpos cetônicos;
* Resposta a nutrientes;
* Metabolismo de álcoois;
* Processos catabólicos de pequenas moléculas;
* Regulação do metabolismo lipídico;
* Transporte de ânions orgânicos;
* Metabolismo de esteroides.

![GO](results/deseq2/GO.pdf)

### KEGG

As principais vias enriquecidas incluíram:

* Metabolismo de éteres lipídicos;
* Digestão e absorção de carboidratos;
* Metabolismo do piruvato;
* Via de sinalização da p53;
* Digestão e absorção de lipídios;
* Biossíntese de hormônios esteroides;
* Metabolismo do retinol;
* Biossíntese de cofatores;
* Metabolismo de glicerofosfolipídios;
* Ritmo circadiano.

![KEGG](results/deseq2/KEGG.pdf)

---

# Discussão

A análise transcriptômica identificou **372 genes diferencialmente expressos**, indicando que as condições experimentais avaliadas promoveram alterações significativas na expressão gênica.

As análises de enriquecimento funcional evidenciaram forte participação de processos relacionados ao metabolismo lipídico, metabolismo energético, metabolismo de esteroides e ritmo circadiano. Esses resultados são biologicamente plausíveis, considerando o papel conhecido do BPA como desregulador endócrino e seu potencial impacto sobre vias metabólicas e hormonais.

Além disso, a identificação da via de sinalização da p53 sugere possíveis respostas celulares relacionadas ao estresse e mecanismos de manutenção da integridade celular.

De forma geral, os resultados obtidos são compatíveis com a hipótese central do artigo original, reforçando que a exposição ao BPA pode provocar alterações importantes no perfil transcriptômico dos organismos estudados.

---

# Referências

1. Wang X. et al. (2020). *Nature Communications*. https://doi.org/10.1038/s41467-020-15847-z

2. Love MI, Huber W, Anders S. **DESeq2: Moderated estimation of fold change and dispersion for RNA-seq data.** Genome Biology (2014).

3. Patro R. et al. **Salmon provides fast and bias-aware quantification of transcript expression.** Nature Methods (2017).

4. Soneson C., Love MI., Robinson MD. **Differential analyses for RNA-seq: transcript-level estimates improve gene-level inferences.** F1000Research (2015).

5. Yu G. et al. **clusterProfiler: an R package for comparing biological themes among gene clusters.** OMICS (2012).
