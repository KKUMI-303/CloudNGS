process FASTQC {

    tag "$sample_id"

    container 'quay.io/biocontainers/fastqc:0.12.1--hdfd78af_0'

    cpus 2

    publishDir "${params.outdir}/fastqc", mode: 'copy'

    input:
    tuple val(sample_id), path(reads)

    output:
    tuple val(sample_id),
          path("*_fastqc.html"),
          path("*_fastqc.zip")

    script:
    """
    fastqc \
        --threads ${task.cpus} \
        --outdir . \
        ${reads.join(' ')}
    """
}
