
process BWA {

    tag "$sample_id"

    container 'staphb/bwa:0.7.17'

    cpus 4

    publishDir "${params.outdir}/bwa", mode: 'copy'

    input:
    tuple val(sample_id),
          path(reads),
          path(reference),
          path(index_files)

    output:
    tuple val(sample_id),
          path("${sample_id}.sam")

    script:
    def read_group = "@RG\\tID:${sample_id}\\tSM:${sample_id}\\tPL:ILLUMINA"

    """
    bwa mem \
        -t ${task.cpus} \
	-R '${read_group}' \
        ${reference} \
        ${reads[0]} \
        ${reads[1]} \
        > ${sample_id}.sam
    """
}
