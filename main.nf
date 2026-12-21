
nextflow.enable.dsl = 2

include { FASTQC } from './modules/fastqc'
include { BWA } from './modules/bwa'
include { SAMTOOLS } from './modules/samtools'
include { GATK_HAPLOTYPECALLER } from './modules/gatk'
include { VALIDATE_VCF } from './modules/validate_vcf'
include { MULTIQC } from './modules/multiqc'

// Parameters

params.reference = "${projectDir}/test_data/variant_calling/reference/ecoli_ci.fa"

params.reference_fai = "${params.reference}.fai"

params.reference_dict = "${projectDir}/test_data/variant_calling/reference/ecoli_ci.dict"

params.bwa_index = [
    "${params.reference}.amb",
    "${params.reference}.ann",
    "${params.reference}.bwt",
    "${params.reference}.pac",
    "${params.reference}.sa"
]


params.validation_script = "${projectDir}/scripts/validate_vcf.py"


workflow {

    // Input validation

    required_inputs = [
        params.reads1,
        params.reads2,
        params.reference,
        params.reference_fai,
        params.reference_dict,
        params.expected_vcf,
        params.validation_script
    ] + params.bwa_index

    required_inputs.each { input_path ->

	def input_file = file(input_path)

	if (!input_file.exists()) {
        error """
        CloudNGS input validation failed.

        Required file not found:
        ${input_path}

        Please check that your reference genome and associated
        index files are correctly supplied.
        """
     }

    }

    reads_ch = Channel.of(
        tuple(
            params.sample_id,
            [
                file(params.reads1),
                file(params.reads2)
            ]
        )
    )

    FASTQC(reads_ch)

    MULTIQC(FASTQC.out.map { sample_id, html, zip -> zip })

    bwa_ch = reads_ch.map { sample_id, reads ->
        tuple(
            sample_id,
            reads,
            file(params.reference),
            params.bwa_index.collect { file(it) }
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
       

    if (params.validate.toBoolean()) {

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

}
