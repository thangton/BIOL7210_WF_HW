#!/usr/bin/env nextflow

nextflow.enable.dsl=2

// -------------------------------------------------------------
// Variant Calling Lite Workflow
// BIOL7210 — Nextflow Assignment
//
// Sequential: BWA_MEM2  ->  (SAMTOOLS_STATS and MOSDEPTH)
// Parallel:   SAMTOOLS_STATS  ||  MOSDEPTH
// -------------------------------------------------------------

include { BWA_MEM2        } from './modules/bwa_mem2.nf'
include { SAMTOOLS_STATS  } from './modules/samtools_stats.nf'
include { MOSDEPTH        } from './modules/mosdepth.nf'

workflow {

    // Build input channel: tuple of metadata map + [read1, read2]
    reads_ch = Channel.fromFilePairs(params.reads, checkIfExists: true)
        .map { sample_id, reads -> [ [id: sample_id], reads ] }

    reference_ch = file(params.reference, checkIfExists: true)

    // Step 1 — align reads (sequential input for everything downstream)
    BWA_MEM2(reads_ch, reference_ch)

    // Steps 2 & 3 — both consume the BAM channel from BWA_MEM2
    // Nextflow sees no dependency between them → runs in parallel
    SAMTOOLS_STATS(BWA_MEM2.out.bam)
    MOSDEPTH(BWA_MEM2.out.bam)
}

workflow.onComplete {
    println "\n=========================================="
    println "Pipeline completed: ${workflow.success ? 'SUCCESS' : 'FAILED'}"
    println "Duration:           ${workflow.duration}"
    println "Results directory:  ${params.outdir}"
    println "==========================================\n"
}
