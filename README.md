# Paired-end RNA-seq Pipeline with Nextflow

## Overview

A modular Nextflow DSL2 pipeline for paired-end RNA-seq preprocessing, quality control, and splice-aware alignment to a reference genome.

The pipeline integrates FastQC, Trim Galore, HISAT2, SAMtools, and MultiQC within Docker containers to simplify dependency management and improve reproducibility.

A demonstration dataset based on human chromosome 22 (GRCh38.p14) and breast cancer RNA-seq samples is available through an automated data preparation script. A prebuilt HISAT2 reference index is distributed through GitHub Releases.

## Workflow

The pipeline performs four main steps:

1. **Raw read quality control:** Assess the quality of raw paired-end sequencing reads using FastQC.
2. **Read trimming:** Remove adapters and low-quality bases using Trim Galore, followed by post-trimming quality control.
3. **Read alignment:** Align trimmed reads to the reference genome using HISAT2 and convert SAM alignments to BAM format using SAMtools.
4. **Quality control reporting:** Aggregate quality control reports, trimming statistics, and alignment summaries using MultiQC.

## Tools

| Tool | Purpose |
|---|---|
| Nextflow DSL2 | Workflow orchestration |
| FastQC | Sequencing read quality control |
| Trim Galore | Adapter removal and quality trimming |
| HISAT2 | Splice-aware read alignment |
| SAMtools | SAM-to-BAM conversion |
| MultiQC | Integrated quality control reporting |
| Docker | Containerised execution |

## Requirements

- Nextflow 25.10 or later
- Java compatible with the installed Nextflow version
- Docker
- Bash
- Git
- wget
- gzip
- tar
- sha256sum

Docker must be installed and running before executing the pipeline.

All bioinformatics tools are provided through Docker container images. No local installation of FastQC, Trim Galore, HISAT2, SAMtools, or MultiQC is required.

## Repository structure

.
├── .gitignore
├── README.md
├── data/
│   └── samples.csv
├── get_data.sh
├── modules/
│   ├── fastqc_pe.nf
│   ├── hisat2_align_pe.nf
│   ├── multiqc.nf
│   └── trim_galore_pe.nf
├── nextflow.config
└── rnaseq_pe.nf

Large input files, reference indices, intermediate files, and analysis results are excluded from Git version control.

The prebuilt HISAT2 reference index is distributed separately through GitHub Releases.

## Getting started

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/nextflow-rnaseq-pe.git

cd nextflow-rnaseq-pe
```

### 2. Prepare the demonstration dataset

Run the data preparation script:

```bash
bash get_data.sh
```

The script automatically:

- Downloads the human chromosome 22 reference sequence (GRCh38.p14) from NCBI.
- Decompresses the reference sequence into FASTA format.
- Downloads the prebuilt HISAT2 index from GitHub Releases.
- Verifies the integrity of the index using SHA-256.
- Downloads publicly available paired-end RNA-seq reads from the Griffith Lab RNA-seq tutorial dataset.
- Extracts the sequencing data.

After successful execution, the data directory will contain:

## Repository structure

```text
.
├── .gitignore
├── README.md
├── data/
│   └── samples.csv
├── get_data.sh
├── modules/
│   ├── fastqc_pe.nf
│   ├── hisat2_align_pe.nf
│   ├── multiqc.nf
│   └── trim_galore_pe.nf
├── nextflow.config
└── rnaseq_pe.nf
```

No manual reference index construction is required.

The reference FASTA file is retained for reference documentation, potential index reconstruction, and future workflow extensions.

### 3. Run the pipeline

Execute the pipeline using the predefined test profile:

```bash
nextflow run rnaseq_pe.nf -profile test
```

The test profile automatically defines the input sample sheet, HISAT2 reference index, and MultiQC report identifier.

### 4. Resume a previous execution

```bash
nextflow run rnaseq_pe.nf -profile test -resume
```

Nextflow reuses cached results from previously completed tasks when applicable.

## Input files

### Sample sheet

The pipeline requires a CSV file containing the paths to paired-end FASTQ files.

The CSV must contain two columns:

- `fastq1`: path to the forward reads.
- `fastq2`: path to the reverse reads.

Example:

```csv
fastq1,fastq2
data/reads/sample1_R1.fastq.gz,data/reads/sample1_R2.fastq.gz
data/reads/sample2_R1.fastq.gz,data/reads/sample2_R2.fastq.gz
```

Each row represents a pair of sequencing reads from a sample.

The paths must point to existing FASTQ files. Relative paths are resolved from the directory where Nextflow is executed.

A sample sheet for the demonstration dataset is provided in `data/samples.csv`.

### Reference genome index

The pipeline requires a compressed HISAT2 index archive in `.tar.gz` format.

A prebuilt reference index is available from the [GitHub Releases page](../../releases/tag/v1.0.0).

| Property | Description |
|---|---|
| Organism | Homo sapiens |
| Reference assembly | GRCh38.p14 |
| Chromosome | 22 |
| Reference source | NCBI |
| Index format | HISAT2 |
| Archive | `chr22_index.tar.gz` |
| Archive size | Approximately 54 MiB |
| Integrity verification | SHA-256 |
| Release | v1.0.0 |

The archive contains HISAT2 index files whose prefix must match the archive name without its extensions.

The index files must be accessible at the root of the extracted archive.

For manual integrity verification:

```bash
cd data

sha256sum -c chr22_index.tar.gz.sha256

cd ..
```

Expected output:

```text
chr22_index.tar.gz: OK
```

## Pipeline parameters

| Parameter | Description | Test profile value |
|---|---|---|
| `--input` | Path to the input sample sheet | `data/samples.csv` |
| `--index` | Path to the compressed HISAT2 index | `data/chr22_index.tar.gz` |
| `--report_id` | MultiQC report identifier | `all_paired-end` |

### Running with a custom dataset

To execute the pipeline using custom input files:

```bash
nextflow run rnaseq_pe.nf \
    --input path/to/samples.csv \
    --index path/to/reference_index.tar.gz \
    --report_id custom_rnaseq
```

The custom reference index must be compatible with HISAT2 and follow the archive structure described above.

## Output files

The pipeline publishes its results into the `results/` directory by default.

```text
results/
├── fastqc/
├── trimming/
├── aligning/
└── multiqc/
```

| Directory | Contents |
|---|---|
| `fastqc/` | Raw read FastQC HTML and ZIP reports |
| `trimming/` | Trimmed FASTQ files, trimming reports, and post-trimming FastQC reports |
| `aligning/` | BAM alignment files and HISAT2 alignment summaries |
| `multiqc/` | Combined HTML report and associated MultiQC data directory |

The main quality control report generated using the test profile is:

```text
results/multiqc/all_paired-end.html
```

This report provides an integrated overview of sequencing read quality, trimming statistics, and alignment performance.

## Execution monitoring

Nextflow provides built-in execution monitoring and reporting capabilities.

To generate additional execution reports:

```bash
nextflow run rnaseq_pe.nf \
    -profile test \
    -with-report execution_report.html \
    -with-timeline timeline.html \
    -with-trace trace.txt
```

| File | Description |
|---|---|
| `execution_report.html` | Workflow execution and resource utilisation report |
| `timeline.html` | Process execution timeline |
| `trace.txt` | Task-level execution metrics |

## Demonstration dataset

### Reference genome

The reference sequence corresponds to human chromosome 22 from the GRCh38.p14 genome assembly.

- Organism: Homo sapiens
- Assembly: GRCh38.p14
- RefSeq accession: GCF_000001405.40
- Chromosome: 22
- Source: [NCBI Reference Genome](https://www.ncbi.nlm.nih.gov/datasets/genome/GCF_000001405.40/)

### RNA-seq data

The demonstration uses publicly available RNA-seq data from the Griffith Lab RNA-seq tutorial.

The dataset includes sequencing data associated with the following cell lines:

| Cell line | Description |
|---|---|
| HCC1395 | Breast cancer cell line |
| HCC1395BL | Matched normal lymphoblastoid cell line |

Source: [Griffith Lab RNA-seq tutorial](https://genomedata.org/rnaseq-tutorial/).

## Reproducibility

The pipeline is designed to support reproducible bioinformatics workflows through:

- Modular Nextflow DSL2 architecture.
- Process-specific Docker container images.
- Automated demonstration dataset preparation.
- Versioned reference index distribution through GitHub Releases.
- SHA-256 reference index integrity verification.
- Configuration profiles for workflow execution.
- Nextflow execution caching and resume functionality.
- Centralised workflow output management.

The separation of workflow source code and large binary reference files keeps the Git repository lightweight while facilitating access to the required reference index.

## Scope and limitations

This pipeline focuses on paired-end RNA-seq preprocessing, quality control, and alignment.

The current implementation does not include:

- Coordinate-based BAM sorting and indexing.
- Gene or transcript expression quantification.
- Differential expression analysis.
- Functional enrichment analysis.

The chromosome 22 reference index is intended for demonstration and testing purposes rather than comprehensive transcriptome analysis.

Alignment statistics obtained using a chromosome-specific reference should not be interpreted as whole-genome alignment metrics.

## Future improvements

- Sample metadata tracking and validation.
- Configurable CPU and memory allocation.
- Multithreaded read alignment and preprocessing.
- BAM sorting and indexing.
- Gene expression quantification using featureCounts.
- Differential expression analysis using DESeq2.
- Automated testing and continuous integration.
- Support for additional reference genomes and execution environments.

## References and acknowledgements

- [Nextflow](https://www.nextflow.io/)
- [Seqera Containers](https://seqera.io/containers/)
- [FastQC](https://www.bioinformatics.babraham.ac.uk/projects/fastqc/)
- [Trim Galore](https://github.com/FelixKrueger/TrimGalore)
- [HISAT2](https://daehwankimlab.github.io/hisat2/)
- [SAMtools](https://www.htslib.org/)
- [MultiQC](https://multiqc.info/)
- [Griffith Lab RNA-seq tutorial](https://genomedata.org/rnaseq-tutorial/)
- [National Center for Biotechnology Information (NCBI)](https://www.ncbi.nlm.nih.gov/)
- [Docker](https://www.docker.com/)