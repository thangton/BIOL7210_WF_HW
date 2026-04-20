process MOSDEPTH {
    tag "$meta.id"
    conda 'bioconda::mosdepth=0.3.12'
    publishDir "${params.outdir}/mosdepth", mode: 'copy'

    input:
    tuple val(meta), path(bam), path(bai)

    output:
    tuple val(meta), path("${meta.id}.mosdepth.summary.txt"), emit: summary
    tuple val(meta), path("${meta.id}.per-base.bed.gz"),     emit: perbase
    path "versions.yml",                                     emit: versions

    script:
    """
    mosdepth \\
        --threads ${task.cpus} \\
        ${meta.id} \\
        ${bam}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        mosdepth: \$(mosdepth --version | sed 's/mosdepth //')
    END_VERSIONS
    """
}
