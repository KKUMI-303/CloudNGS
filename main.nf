nextflow.enable.dsl = 2

include { FASTQC } from './modules/fastqc'

params.reads1 = "${projectDir}/test_data/variant_calling/fastq/ci_samples_1.fastq"
params.reads2 = "${projectDir}/test_data/variant_calling/fastq/ci_samples_2.fastq"

workflow {

    reads_ch = Channel.of(
        tuple(
            'ci_samples',
            [
                file(params.reads1),
                file(params.reads2)
            ]
        )
    )

    FASTQC(reads_ch)
}
