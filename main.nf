
nextflow.enable.dsl = 2

include { FASTQC } from './modules/fastqc'
include { BWA } from './modules/bwa'
include { SAMTOOLS } from './modules/samtools'
include { GATK_HAPLOTYPECALLER } from './modules/gatk'
include { VALIDATE_VCF } from './modules/validate_vcf'


params.reads1 = "${projectDir}/test_data/variant_calling/fastq/ci_samples_1.fastq"
params.reads2 = "${projectDir}/test_data/variant_calling/fastq/ci_samples_2.fastq"
params.reference = "${projectDir}/test_data/variant_calling/reference/ecoli_ci.fa"
params.reference_fai = "${params.reference}.fai"
params.reference_dict = "${projectDir}/test_data/variant_calling/reference/ecoli_ci.dict"
params.expected_vcf = "${projectDir}/test_data/variant_calling/expected/expected.vcf"
params.validation_script = "${projectDir}/scripts/validate_vcf.py"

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

    bwa_ch = reads_ch.map { sample_id, reads ->
        tuple(
            sample_id,
            reads,
            file(params.reference),
            [
                file("${params.reference}.amb"),
                file("${params.reference}.ann"),
                file("${params.reference}.bwt"),
                file("${params.reference}.pac"),
                file("${params.reference}.sa")
            ]
        )
    }

    BWA(bwa_ch)

    SAMTOOLS(BWA.out)

    gatk_input_ch = SAMTOOLS.out.map { sample_id, bam, bai ->
    tuple(
        sample_id,
        bam,
        bai,
        file(params.reference),
        file(params.reference_fai),
        file(params.reference_dict)
         )
    }

    GATK_HAPLOTYPECALLER(gatk_input_ch)


    validation_input_ch = GATK_HAPLOTYPECALLER.out.map {
    sample_id, observed_vcf ->

    tuple(
        sample_id,
        observed_vcf,
        file(params.expected_vcf),
        file(params.validation_script)
         )
     }

    VALIDATE_VCF(validation_input_ch)

}
