# HW 10. Data analysis

Вам дан ноутбук `HW10_Data_analysis.ipynb`. Откройте его и решите предложенные в нём задания. Можно использовать **любые** библиотеки.

### Форма сдачи

Сделайте форк, решите задание локально и отправьте пуш в мой репозиторий. Ссылку на пуш никуда прикладывать не надо. НЕ НАДО создавать копию этого ноутбука.

Удачи! ✨✨


### Data preparation

Convert BigWig files to bedGraph:

```
bigWigToBedGraph data/SmallRNAseq_desease.bigWig data/SmallRNAseq_desease.bedGraph
bigWigToBedGraph data/SmallRNAseq_health.bigWig data/SmallRNAseq_health.bedGraph
```

Download the GRCh38.p13 genome annotation (GENCODE v43):

```
wget -P data/ https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_43/gencode.v43.annotation.gff3.gz
```

Select gene records and required columns:

```
zcat data/gencode.v43.annotation.gff3.gz | awk -F '\t' 'BEGIN {OFS="\t"} $3=="gene" {print $1,$4,$5,$7,$9}' > data/genes.tsv
```