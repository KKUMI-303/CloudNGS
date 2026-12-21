process MULTIQC {

    container 'quay.io/biocontainers/multiqc:1.25.1--pyhdfd78af_0'

    publishDir "${params.outdir}/multiqc", mode: 'copy'

    input:
    path(fastqc_files)

    output:
    path("multiqc_report.html")

    script:
    """
    multiqc . \
        --filename multiqc_report.html \
        --force
    """
}
