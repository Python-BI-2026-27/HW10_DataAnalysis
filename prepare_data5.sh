#!/usr/bin/env bash
set -euo pipefail

url="https://ftp.ensembl.org/pub/release-98/gff3/homo_sapiens/Homo_sapiens.GRCh38.98.chromosome.15.gff3.gz"
output="data/ensembl98.chr15.genes.tsv.gz"

# Оставляем гены 15 хромосомы 
curl -fsSL "$url" | gzip -dc |
    awk -F '\t' '$1 == "15" && $9 ~ /^ID=gene:/ {
        print "chr15\t" $4 "\t" $5 "\t" $7 "\t" $9
    }' | gzip -n > "$output.tmp"

# Заменяем готовый файл после успешной обработки.
mv "$output.tmp" "$output"
