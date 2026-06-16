import os

# -------------------------
# SAMPLES
# -------------------------
import pandas as pd

samples = pd.read_csv("samples.tsv", sep="\t")
SAMPLES = samples["sample"].tolist()

# -------------------------
# FINAL RULE
# -------------------------
rule all:
    input:
        "results/fastqc/multiqc_report.html",
        "results/deseq2/results_all.csv",
        "results/deseq2/PCA.png",
        "results/deseq2/volcano.png",
        "results/deseq2/MA.png",
        "results/deseq2/heatmap.png",
        "results/deseq2/GO.pdf",
        "results/deseq2/KEGG.pdf"

# -------------------------
# SRA DOWNLOAD
# -------------------------
rule prefetch_sra:
    output:
        "data/sra/{sample}/{sample}.sra"
    params:
        srr=lambda wc: samples.loc[samples["sample"] == wc.sample, "srr"].values[0]
    log:
        "logs/{sample}.prefetch.log"
    conda:
        "envs/sra-tools.yaml"
    shell:
        """
        mkdir -p data/sra logs

        prefetch {params.srr} -O data/sra > {log} 2>&1

        mv data/sra/{params.srr} data/sra/{wildcards.sample} || true
        mv data/sra/{wildcards.sample}/{params.srr}.sra \
           data/sra/{wildcards.sample}/{wildcards.sample}.sra || true
        """

# -------------------------
# FASTQ DUMP
# -------------------------
rule fasterq:
    input:
        "data/sra/{sample}/{sample}.sra"
    output:
        "data/raw/{sample}_1.fastq.gz",
        "data/raw/{sample}_2.fastq.gz"
    log:
        "logs/{sample}.fasterq.log"
    threads: 4
    conda:
        "envs/sra-tools.yaml"
    shell:
        """
        mkdir -p data/raw tmp

        fasterq-dump {input} \
            --threads {threads} \
            -O data/raw \
            -t tmp > {log} 2>&1

        pigz -f data/raw/{wildcards.sample}_1.fastq
        pigz -f data/raw/{wildcards.sample}_2.fastq
        """

# -------------------------
# FASTQC
# -------------------------
rule fastqc:
    input:
        "data/raw/{sample}_{mate}.fastq.gz"
    output:
        "results/fastqc/{sample}_{mate}_fastqc.zip"
    threads: 2
    conda:
        "envs/sra-tools.yaml"
    shell:
        """
        mkdir -p results/fastqc

        fastqc {input} --outdir results/fastqc --threads {threads}
        """

# -------------------------
# MULTIQC
# -------------------------
rule multiqc:
    input:
        expand("results/fastqc/{sample}_{mate}_fastqc.zip",
               sample=SAMPLES,
               mate=[1,2])
    output:
        "results/fastqc/multiqc_report.html"
    conda:
        "envs/sra-tools.yaml"
    shell:
        """
        multiqc results/fastqc -o results/fastqc --force
        """

# -------------------------
# SALMON INDEX
# -------------------------
rule salmon_index:
    input:
        "reference/cdna.fa"
    output:
        directory("reference/salmon_index")
    conda:
        "envs/sra-tools.yaml"
    shell:
        """
        salmon index -t {input} -i {output}
        """

# -------------------------
# SALMON QUANT
# -------------------------
rule salmon_quant:
    input:
        r1="data/raw/{sample}_1.fastq.gz",
        r2="data/raw/{sample}_2.fastq.gz",
        idx="reference/salmon_index"
    output:
        "results/salmon/{sample}/quant.sf"
    threads: 4
    conda:
        "envs/sra-tools.yaml"
    shell:
        """
        salmon quant -i {input.idx} \
            -l A \
            -1 {input.r1} \
            -2 {input.r2} \
            -p {threads} \
            -o results/salmon/{wildcards.sample}
        """

# -------------------------
# TXIMPORT
# -------------------------
rule tximport:
    input:
        expand("results/salmon/{sample}/quant.sf", sample=SAMPLES),
        "reference/tx2gene.tsv",
        "scripts/tximport.R",
        "samples.tsv"
    output:
        "results/deseq2/txi.rds"
    conda:
        "envs/rnaseq.yaml"
    shell:
        """
        mkdir -p results/deseq2
        Rscript scripts/tximport.R
        """
# -------------------------
# DESEQ2
# -------------------------
rule deseq2:
    input:
        "results/deseq2/txi.rds",
        "scripts/deseq2.R"
    output:
        "results/deseq2/results_all.csv"
    conda:
        "envs/rnaseq.yaml"
    shell:
        """
        Rscript scripts/deseq2.R
        """

# -------------------------
# PLOTS
# -------------------------
rule plots:
    input:
        "results/deseq2/txi.rds",
        "results/deseq2/results_all.csv"
    output:
        "results/deseq2/PCA.png",
        "results/deseq2/volcano.png",
        "results/deseq2/MA.png",
        "results/deseq2/heatmap.png"
    conda:
        "envs/rnaseq.yaml"
    shell:
        """
        Rscript scripts/plots.R
        """

# -------------------------
# ENRICHMENT
# -------------------------
rule enrichment:
    input:
        "results/deseq2/results_all.csv"
    output:
        "results/deseq2/GO.pdf",
        "results/deseq2/KEGG.pdf"
    conda:
        "envs/rnaseq.yaml"
    shell:
        """
        Rscript scripts/enrichment.R
        """
#Make tx2gene
rule make_tx2gene:
    input:
        "reference/genes.gtf"
    output:
        "reference/tx2gene.tsv"
    shell:
        r'''
        echo -e "TXNAME\tGENEID" > {output}
        awk '$3=="transcript"' {input} | \
        sed -E 's/.*gene_id "([^"]+)".*transcript_id "([^"]+)".*/\2\t\1/' \
        >> {output}
        '''
