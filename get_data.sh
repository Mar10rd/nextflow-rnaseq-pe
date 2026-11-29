#!/bin/bash

set -euo pipefail

# Create a directory to store the data
mkdir -p data
cd data

# Download human chromosome 22 (GRCh38.p14) from NCBI
wget -c https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/001/405/GCF_000001405.40_GRCh38.p14/GCF_000001405.40_GRCh38.p14_assembly_structure/Primary_Assembly/assembled_chromosomes/FASTA/chr22.fna.gz

# Decompress the reference genome
gzip -dc chr22.fna.gz > chr22.fa

# Download the prebuilt HISAT2 reference index
RELEASE_URL="https://github.com/Mar10rd/nextflow-rnaseq-pe/releases/download/v1.0.0"

wget -c "${RELEASE_URL}/chr22_index.tar.gz"
wget -c "${RELEASE_URL}/chr22_index.tar.gz.sha256"

# Verify index integrity
sha256sum -c chr22_index.tar.gz.sha256

# Create a directory to store the RNA-seq data
mkdir -p reads
cd reads

# Download breast cancer RNA-seq samples from Griffith Lab
# Cell lines: HCC1395 (tumor) and HCC1395BL (normal)
wget -c https://genomedata.org/rnaseq-tutorial/practical.tar

# Extract RNA-seq FASTQ files
tar -xvf practical.tar

# Exit the data directory
cd ../..