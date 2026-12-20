
process VALIDATE_VCF {

    tag "$sample_id"

    container 'python:3.12-slim'

    cpus 1

    publishDir "${params.outdir}/validation", mode: 'copy'

    input:
    tuple val(sample_id),
          path(observed_vcf),
          path(expected_vcf),
          path(validation_script)

    output:
    tuple val(sample_id),
          path("${sample_id}.validation.txt")

    script:
    """
    python ${validation_script} \
        --expected ${expected_vcf} \
        --observed ${observed_vcf} \
        > ${sample_id}.validation.txt
    """
}
