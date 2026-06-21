# Whole-Genome Hybrid Assembly & Annotation

<div align="center">

# 🔬 Whole-Genome Hybrid Assembly & Annotation

[![Conda](https://img.shields.io/badge/Environment-Conda-lightgrey)](#)
[![Bioinformatics](https://img.shields.io/badge/Domain-Bioinformatics-blue.svg)]()
[![Pipeline](https://img.shields.io/badge/Workflow-Automated%20Bash-orange.svg)]()

*A simple, step-by-step pipeline to build a genome assembly using short and long reads, check its quality, and find important bacterial genes.*

</div>

---

## Overview
This repository contains a clean, automated workflow to create a high-quality hybrid genome assembly for a multidrug-resistant ***Bacteroides fragilis*** clinical isolate (strain **S01**, accession **DCMSKEJBY0001B**).

The entire pipeline runs using simple Bash scripts. It uses Conda to manage all software packages automatically, so you can clean raw data, build genomes, run quality checks, find plasmids, and identify antibiotic resistance genes without manual effort.

---

## Data Summary

The pipeline automatically downloads and processes these datasets from the NCBI Sequence Read Archive (SRA) under BioProject **PRJNA244942**:

| Platform / Sequencing Instrument | Accession ID | Read Type | Core Utility in Pipeline |
| :--- | :--- | :--- | :--- |
| **Illumina MiSeq** | `SRR8893090` | 150 bp Paired-End | Error-correction, polishing, and short-only assembly tracking |
| **Oxford Nanopore MinION** | `SRR8893087` | Long Reads | Run 1 raw sequence dataset |
| **Oxford Nanopore MinION** | `SRR8893086` | Long Reads | Run 2 raw sequence dataset (Primary long-read input) |
| **PacBio Sequel** | `SRR8893091` | Long Reads | High-accuracy long reads |

> **Note:** Raw sequence files are very large, so they are not kept inside this repository. The `00_raw_reads/metadata.csv` file provides all the information needed to download them automatically.

---

## Repository Structure

```text
WGS_hybrid_genome_assembly/
├── 00_papers/
│   └── mgen000312.pdf             # Main research paper for reference
├── 01_raw_reads/
│   ├── long_reads/
│   │   └── metadata.csv           # SRA metadata for downloading long reads
│   └── short_reads/
│       └── metadata.csv           # SRA metadata for downloading short reads
├── download_reads.sh              # Script to download raw data from NCBI SRA using grabseqs
├── installation.sh                # Script to set up Conda environments and download databases
├── analysis.sh                    # Master pipeline script that runs the entire analysis
└── README.md                      # Pipeline documentation
```

### Installation & Setup
1. Clone the repository
   ```bash
   git clone https://github.com/fanaeahmedattari/WGS_hybrid_genome_assembly.git
   cd WGS_hybrid_genome_assembly
   ```
2. Run the automated installer (creates Conda environments, downloads reference databases to `~/databases_important/`)
   ```bash
   bash installation.sh
   ```

**Conda Environments Created Automatically**

- `grabseqs`: Tools to download raw data (grabseqs, sra-tools, pigz).
- `01_short_read_qc`: FastQC & fastp.
- `02_multiqc`: MultiQC aggregation.
- `03a_long_read_nanoplot`: NanoPlot visualisation.
- `03b_long_read_nanofilt`: NanoFilt filtering.
- `03c_long_read_filtlong`: Optional strict filtering via filtlong.
- `04_unicycler`: Hybrid assembly.
- `04a_checkm2`: Genome completeness/contamination.
- `04b_quast`: Assembly metrics.
- `04c_busco`: Single-copy ortholog completeness.
- `05_genome_annotation`: Prokka & Bakta.
- `06_plassembler`: Plasmid recovery.
- `07_abricate`: AMR screening.
- `08_genomad`: Virus/phage/plasmid detection.
- `gtdbtk-2.6.1`: Taxonomic classification.

### How to Run the Pipeline
**Step 1:** Download the raw data (requires internet)
```bash
conda activate grabseqs
bash download_reads.sh
```

**Step 2:** Run the main analysis script
```bash
bash analysis.sh
```

### Step‑by‑Step Workflow (excerpt from `analysis.sh`)

```
[ Raw Data Input ]
                     (download_reads.sh)
                              │
               ┌──────────────┴──────────────┐
               ▼                             ▼
       [ Illumina PE ]               [ Long Reads ]
        (sample_1/2)                 (sample_long)
               │                             │
        ┌──────┴──────┐                      ▼
        ▼             ▼                  NanoPlot (Pre-QC)
     FastQC        fastp                     │
        │             │                      ▼
     MultiQC   (sample_processed)        NanoFilt
                      │                      │
                      │               (sample_filtered)
                      │                      │
                      │   ┌──────────────────┤
                      ▼   ▼                  ▼
               ┌────────────────────────────────┐
               │        Unicycler Engine        │
               │  - Short-Only Assembly         │
               │  - Long-Only Assembly          │
               │  - Hybrid Assembly Scaffold    │
               └────────────────────────────────┘
                               │
       ┌───────────────────────┼───────────────────────┐
       ▼                       ▼                       ▼
[ Quality Audit ]        [ Annotation ]         [ Mobile Elements & AMR ]
  - CheckM2                - Prokka               - Plassembler
  - QUAST                  - Bakta                - ABRicate (NCBI/CARD)
  - BUSCO                                         - geNomad Profiling
       │                                               │
       └───────────────────────┬───────────────────────┘
                               ▼
                        [ GTDB-Tk Run ]
                     (Taxonomic Placement)
```

**Key Analyses**

- **Short‑Read QC:** FastQC → fastp (adapter trimming, quality filter `$Q < 25`) → MultiQC.
- **Long‑Read QC:** NanoPlot (report) → NanoFilt (keep reads `$Q > 8`, length ≥ 1000 bp, head‑crop 50 bp).
- **Genome Assembly (Unicycler):** Generates three assemblies (short‑only, long‑only, hybrid).
- **Assembly Quality:** CheckM2, QUAST, BUSCO (bacteria_odb12).
- **Annotation:** Prokka + Bakta (light DB).
- **Plasmid Recovery:** Plassembler.
- **AMR Screening:** ABRicate (NCBI, ResFinder, CARD, VFDB).
- **Mobile Elements:** geNomad (viruses, phages, plasmids).
- **Taxonomy:** GTDB‑Tk placement.

### Technical Tips
- **Thread Allocation:** Adjust `-t`/`-c` flags in scripts to match your CPU cores.
- **Database Paths:** Scripts export `CHECKM2DB`, `BAKTA_DB`, `GTDBTK_DATA_PATH` automatically—keep them unchanged.
- **Storage:** Minimum 200 GB free; GTDB‑Tk alone needs ~140 GB.

---

### Author
**Fana e Ahmed Attari** – [GitHub profile](https://github.com/fanaeahmedattari)