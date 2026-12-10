# Exploratory Data Analysis & Bioinformatics Pipeline (`HW10_DataAnalysis`)

## Overview
This repository contains a Python-based data analysis project exploring clinical pharmacogenomics data (`warfarin.csv`) and genomic datasets (`ChIP-seq`, `Small RNA-seq`, and `GRCh38` gene annotations). 

Author: Angelina Popova

---

## Project Structure
```text
HW10_DataAnalysis/
├── data/
│   ├── CTCF_neurons.bigNarrowPeak      # ChIP-seq binding peaks for CTCF in neurons
│   ├── SMC3_neurons.bigNarrowPeak      # ChIP-seq binding peaks for SMC3 in neurons
│   ├── SmallRNAseq_desease.bigWig      # Raw BigWig signal track (disease condition)
│   ├── SmallRNAseq_desease.bedGraph    # Converted bedGraph track (disease condition)
│   ├── SmallRNAseq_health.bigWig       # Raw BigWig signal track (healthy control)
│   ├── SmallRNAseq_health.bedGraph     # Converted bedGraph track (healthy control)
│   ├── genes_grch38.gff3               # Filtered GRCh38.p13 gene-level annotation
│   └── warfarin.csv                    # Clinical dataset on warfarin dosing and INR dynamics
├── boxplot.png                         # Reference plot for RNA-seq signal comparison
├── spaghetti_plot.png                  # Reference plot for longitudinal INR trajectories
├── HW10_DataAnalysis.ipynb             # Main Jupyter Notebook with code, plots, and conclusions
└── README.md                           # Project documentation
```


---

## Analysis Pipeline

### Part 1: Clinical Data Analysis (`warfarin.csv`)
* **Data Preprocessing & Exploration:** Cleaning missing values, inspecting patient demographics, genetic variants, and therapeutic dosing regimens.
* **Longitudinal Visualization:** Modeling individual patient International Normalized Ratio (INR) trajectories over time using spaghetti plots (see `spaghetti_plot.png` for reference formatting).

### Part 2: Multi-Omics & Genomic Interval Analysis

#### 1. Format Conversion & Genome Annotation
* Converted binary `.bigWig` files (`SmallRNAseq_desease` and `SmallRNAseq_health`) into plain-text `.bedGraph` format using UCSC `bigWigToBedGraph`.

```bash
# Download UCSC bigWigToBedGraph utility (macOS ARM64)
rsync -aP rsync://hgdownload.soe.ucsc.edu/genome/admin/exe/macOSX.arm64/bigWigToBedGraph ./
chmod +x bigWigToBedGraph

# Convert binary BigWig files to plain-text bedGraph format
./bigWigToBedGraph data/SmallRNAseq_desease.bigWig data/SmallRNAseq_desease.bedGraph
./bigWigToBedGraph data/SmallRNAseq_health.bigWig data/SmallRNAseq_health.bedGraph
```


* Extracted `gene` entries from the GENCODE v42 (`GRCh38.p13`) GFF3 annotation and parsed `gene_name` attributes.

```bash
# Download GENCODE v42 GFF3 annotation archive
rsync -aP rsync://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_42/gencode.v42.annotation.gff3.gz ./

# Decompress on the fly, skip header comments, and keep only 'gene' features
gzcat gencode.v42.annotation.gff3.gz | awk -F'\t' '\$1 !~ /^#/ && \$3 == "gene"' > data/genes_grch38.gff3
```

* Standardized schemas across `CTCF`, `SMC3`, `RNA-seq`, and `genes` DataFrames.

#### 2. ChIP-seq Peak Co-localization & Promoter Mapping (`chr15`)
* Identified overlapping binding intervals between `CTCF` and `SMC3` (cohesin subunit) on chromosome 15.
* Merged overlapping peak boundaries, ranked co-occupied regions by combined signal intensity, and selected the **top 100 peaks**.
* Mapped strand-aware transcription start sites onto the top 100 peaks to identify target genes regulated by CTCF–SMC3 complexes.

#### 3. Differential Small RNA-seq Expression Analysis (`chr15`)
* Expanded genomic intervals from `bedGraph` tracks into single-nucleotide positions.
* Applied the two-sided **Mann–Whitney U test** (`scipy.stats.mannwhitneyu`) to compare skewed, non-normally distributed expression intensities between `Health` and `Desease` cohorts ($p \ll 0.05$).
* Visualized signal distributions on a logarithmic scale using `seaborn` boxplots with statistical significance annotations (matching `boxplot.png`).

---

## Requirements & Setup

### Python Dependencies
* `Python 3.10+`
* `pandas`
* `numpy`
* `scipy`
* `matplotlib`
* `seaborn`

### Command-Line Tools (for preprocessing raw genomic tracks)
* UCSC Genome Browser utilities (`bigWigToBedGraph`)
* Standard Unix text-processing tools (`gzcat`, `awk`)
---
