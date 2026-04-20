process BWA_MEM2 {
    tag "$meta.id"
    conda 'bioconda::bwa-mem2=2.3 bioconda::samtools=1.22.1'
    publishDir "${params.outdir}/bwa_mem2", mode: 'copy'

    input:
    tuple val(meta), path(reads)
    path  reference

    output:
    tuple val(meta), path("${meta.id}.sorted.bam"), path("${meta.id}.sorted.bam.bai"), emit: bam
    path "versions.yml",                                                                emit: versions

    script:
    """
    # Index the reference (bwa-mem2 needs its own index files)
    bwa-mem2 index ${reference}

    # Map reads, convert SAM->BAM, and sort in one piped command
    bwa-mem2 mem \\
        -t ${task.cpus} \\
        -R "@RG\\tID:${meta.id}\\tSM:${meta.id}\\tLB:${meta.id}\\tPL:ILLUMINA" \\
        ${reference} \\
        ${reads[0]} ${reads[1]} \\
      | samtools sort -@ ${task.cpus} -O bam -o ${meta.id}.sorted.bam -

    # Index the sorted BAM (required by downstream tools)
    samtools index ${meta.id}.sorted.bam

    # Record tool versions for reproducibility
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        bwa-mem2: \$(bwa-mem2 version 2>&1 | tail -n1)
        samtools: \$(samtools --version | head -n1 | sed 's/samtools //')
    END_VERSIONS
    """
}
