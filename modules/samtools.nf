
process SAMTOOLS {

    tag "$sample_id"

    container 'staphb/samtools:1.21'

    cpus 4

    publishDir "${params.outdir}/samtools", mode: 'copy'

    input:
    tuple val(sample_id),
          path(sam_file)

    output:
    tuple val(sample_id),
          path("${sample_id}.sorted.bam"),
          path("${sample_id}.sorted.bam.bai")

    script:
    """
    samtools view \
        -@ ${task.cpus} \
        -u \
        ${sam_file} | \
    samtools sort \
        -@ ${task.cpus} \
        -o ${sample_id}.sorted.bam -

    samtools index \
        -@ ${task.cpus} \
        ${sample_id}.sorted.bam
    """
}
