process SAMTOOLS_STATS {
    tag "$meta.id"
    conda 'bioconda::samtools=1.22.1'
    publishDir "${params.outdir}/samtools_stats", mode: 'copy'

    input:
    tuple val(meta), path(bam), path(bai)

    output:
    tuple val(meta), path("${meta.id}.stats.txt"), emit: stats
    path "versions.yml",                           emit: versions

    script:
    """
    samtools stats -@ ${task.cpus} ${bam} > ${meta.id}.stats.txt

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        samtools: \$(samtools --version | head -n1 | sed 's/samtools //')
    END_VERSIONS
    """
}
