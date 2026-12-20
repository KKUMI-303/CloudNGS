
process GATK_HAPLOTYPECALLER {

    tag "$sample_id"

    container 'broadinstitute/gatk:4.6.2.0'

    cpus 4

    publishDir "${params.outdir}/gatk", mode: 'copy'

    input:
    tuple val(sample_id),
          path(bam),
          path(bai),
          path(reference),
          path(reference_fai),
          path(reference_dict)

    output:
    tuple val(sample_id),
          path("${sample_id}.raw.vcf")

    script:
    """
    gatk HaplotypeCaller \
        -R ${reference} \
        -I ${bam} \
        -O ${sample_id}.raw.vcf \
        --sample-ploidy 1 \
        --native-pair-hmm-threads ${task.cpus}
    """
}
