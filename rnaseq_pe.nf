#!/usr/bin/env nextflow

// Module INCLUDE statements
include { FASTQC } from './modules/fastqc_pe.nf'
include { TRIM_GALORE } from './modules/trim_galore_pe.nf'
include { HISAT2_ALIGN } from './modules/hisat2_align_pe.nf'
include { MULTIQC } from './modules/multiqc.nf'

/*
 * Pipeline parameters
 */
 params {
// Primary input
input: Path
// Reference genome index
index: Path
// Report ID
report_id: String
 }

workflow {

    main:
    // Create input channel
    read_ch = channel.fromPath(params.input)
    .splitCsv(header: true)
    .map { row -> [file(row.fastq1), file(row.fastq2)] }

    // Call processes
    FASTQC(read_ch)
    TRIM_GALORE(read_ch)
    HISAT2_ALIGN(TRIM_GALORE.out.trimmed_reads, file(params.index))

    // Comprehensive QC report generation
    multiqc_files_ch = channel.empty().mix(
        FASTQC.out.zip,
        FASTQC.out.html,
        TRIM_GALORE.out.fastqc_reports_1,
        TRIM_GALORE.out.fastqc_reports_2,
        TRIM_GALORE.out.trimming_report,
        HISAT2_ALIGN.out.log
    )
    multiqc_files_list = multiqc_files_ch.collect()
    MULTIQC(multiqc_files_list, params.report_id)


    publish:
    // Declare outputs to publish
    fastqc_zip =FASTQC.out.zip
    fastqc_html = FASTQC.out.html
    trimmed_reads = TRIM_GALORE.out.trimmed_reads
    trimming_report = TRIM_GALORE.out.trimming_report
    trimming_fastqc_1 = TRIM_GALORE.out.fastqc_reports_1
    trimming_fastqc_2 = TRIM_GALORE.out.fastqc_reports_2
    aligning_log = HISAT2_ALIGN.out.log
    aligned_bam = HISAT2_ALIGN.out.bam
    multiqc_report = MULTIQC.out.report
    multiqc_data = MULTIQC.out.data
}

output {
    // Configure publish targets
    fastqc_zip {
        path 'fastqc'
    }
    fastqc_html {
        path 'fastqc'
    }
    trimmed_reads {
        path 'trimming'
    }
    trimming_report {
        path 'trimming'  
    }
    trimming_fastqc_1 {
        path 'trimming'
    }
    trimming_fastqc_2 {
        path 'trimming'
    }
    aligning_log {
        path 'aligning'
    }
    aligned_bam {
        path 'aligning'
    }
     multiqc_report {
        path 'multiqc'
    }
    multiqc_data {
        path 'multiqc'
    }
}