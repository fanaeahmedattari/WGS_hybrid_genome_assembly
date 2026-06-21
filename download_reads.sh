#!/usr/bin/env bash

set -euo pipefail

# Log file for progress
LOGFILE="download_reads.log"
exec > >(tee -a "$LOGFILE") 2>&1

# NOTE: Before running this script, ensure the 'grabseqs' conda environment is created and activated:
#   conda create -n grabseqs -y
#   conda activate grabseqs
#   conda install python=3.9 -y
#   pip install grabseqs
#   conda install conda-forge::pigz -y
#   conda install bioconda::sra-tools -y
#   grabseqs --help

conda activate grabseqs
# Ensure output directories exist
mkdir -p 01_raw_reads/short_reads
mkdir -p 01_raw_reads/long_reads

# Download reads with informative messages
echo "Downloading Illumina short reads..."
grabseqs sra -t 4 -m metadata.csv -o ./01_raw_reads/short_reads -r 4 SRR8893090

echo "Downloading Nanopore long reads (SRR8893087)..."
grabseqs sra -t 4 -m metadata.csv -o ./01_raw_reads/long_reads -r 4 SRR8893087

echo "Downloading Nanopore long reads (SRR8893086)..."
grabseqs sra -t 4 -m metadata.csv -o ./01_raw_reads/long_reads -r 4 SRR8893086

echo "Downloading PacBio long reads..."
grabseqs sra -t 4 -m metadata.csv -o ./01_raw_reads/long_reads -r 4 SRR8893091

echo "All downloads completed successfully."

