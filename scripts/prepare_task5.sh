
#!/usr/bin/env bash

set -euo pipefail

# Download converter
if [[ ! -x tools/bigWigToBedGraph ]]; then
    wget -O tools/bigWigToBedGraph \
        https://hgdownload.soe.ucsc.edu/admin/exe/linux.x86_64/bigWigToBedGraph
    chmod +x tools/bigWigToBedGraph
fi

# Convert RNA-seq files
tools/bigWigToBedGraph data/SmallRNAseq_desease.bigWig \
    results/bedgraph/rnaseq_disease.bedGraph

tools/bigWigToBedGraph data/SmallRNAseq_health.bigWig \
    results/bedgraph/rnaseq_health.bedGraph

# Prepare ChIP-seq data
for protein in CTCF SMC3; do
    awk 'BEGIN {
        FS=OFS="\t"
        print "chr","start","stop","strand","signalValue"
    }
    NF >= 7 {
        print $1,$2,$3,$6,$7
    }' "data/${protein}_neurons.bigNarrowPeak" \
        > "results/tables/${protein,,}.tsv"
done

# Combine RNA-seq data
{
    printf "chr\tstart\tstop\tsignalValue\tsample\n"

    awk 'BEGIN {FS=OFS="\t"} NF >= 4 {
        print $1,$2,$3,$4,"disease"
    }' results/bedgraph/rnaseq_disease.bedGraph

    awk 'BEGIN {FS=OFS="\t"} NF >= 4 {
        print $1,$2,$3,$4,"health"
    }' results/bedgraph/rnaseq_health.bedGraph
} > results/tables/rnaseq.tsv

# Download genome annotation
if [[ ! -s data/gencode.v39.annotation.gff3.gz ]]; then
    wget -O data/gencode.v39.annotation.gff3.gz \
        https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_39/gencode.v39.annotation.gff3.gz
fi

# Extract gene coordinates and names
zcat data/gencode.v39.annotation.gff3.gz |
awk -F '\t' 'BEGIN {
    OFS="\t"
    print "chr","start","stop","strand","gene"
}
!/^#/ && $3=="gene" {
    gene=""
    n=split($9, a, ";")

    for (i=1; i<=n; i++) {
        if (a[i] ~ /^gene_name=/) {
            gene=substr(a[i], 11)
            break
        }
    }

    if (gene != "") {
        print $1,$4-1,$5,$7,gene
    }
}' > results/tables/genes.tsv

# Extract chromosome 15
awk -F '\t' 'BEGIN {OFS="\t"}
NR==1 || $1=="chr15"' \
    results/tables/genes.tsv \
    > results/tables/genes_chr15.tsv

# Check output
echo "CTCF:"
wc -l results/tables/ctcf.tsv

echo "SMC3:"
wc -l results/tables/smc3.tsv

echo "RNA-seq:"
wc -l results/tables/rnaseq.tsv

echo "Genes:"
wc -l results/tables/genes.tsv
wc -l results/tables/genes_chr15.tsv

