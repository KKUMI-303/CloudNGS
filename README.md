# CloudNGS

**CloudNGS** is a modular, containerized bioinformatics workflow platform built using Nextflow DSL2 and Docker.

The project aims to develop reproducible and scalable bioinformatics pipelines that can execute locally and eventually on AWS cloud infrastructure.

The platform is being developed around two core bioinformatics workflows:

- Whole-genome sequencing (WGS) variant calling.
- RNA sequencing (RNA-seq) analysis.

---

## Project Status

### Implemented: Variant Calling Pipeline

The variant-calling workflow has been successfully developed and tested locally.

The pipeline currently includes:

- **FastQC:** Sequencing read quality control.
- **MultiQC:** Consolidated quality-control reporting.
- **BWA-MEM:** Read alignment against a reference genome.
- **SAMtools:** BAM conversion, sorting and indexing.
- **GATK HaplotypeCaller:** Variant identification and calling.
- **Python:** Automated VCF validation against an expected variant dataset.

Additional implemented functionality:

- Modular Nextflow DSL2 architecture.
- Individual Docker containers for each bioinformatics tool.
- Configurable input parameters.
- Reference genome and index file validation.
- Optional VCF benchmark validation.
- Centralized process resource configuration.
- Local execution profiles.

The current test dataset contains five expected E. coli variants. Automated validation successfully confirms recovery of all five expected variants without unexpected variants.

### Planned Development

- RNA-seq workflow implementation.
- Automated RNA-seq validation.
- AWS cloud infrastructure integration.
- Cloud-based workflow execution.

---

## Architecture

### Current Variant Calling Workflow

```text
                 Paired-end FASTQ
                        |
                        v
                      FastQC
                        |
                        v
                     MultiQC
                        |
                        v
                       BWA
                        |
                        v
                    SAMtools
                        |
                        v
               GATK HaplotypeCaller
                        |
                        v
                       VCF
                        |
                        v
                Python Validation
```

MultiQC collects FastQC reports independently of the variant-calling branch.

VCF validation is optional and can be enabled or disabled through workflow parameters.

### Planned RNA-seq Workflow

```text
                 Paired-end FASTQ
                        |
                        v
                      FastQC
                        |
                        v
                     MultiQC
                        |
                        v
                      HISAT2
                        |
                        v
                    SAMtools
                        |
                        v
                  featureCounts
                        |
                        v
                     DESeq2
                        |
                        v
              Differential Expression
```

---

## Repository Structure

```text
CloudNGS/
│
├── README.md
├── main.nf
├── nextflow.config
│
├── conf/
│   ├── base.config
│   ├── local.config
│   └── docker.config
│
├── workflows/
│
├── modules/
│   ├── fastqc.nf
│   ├── multiqc.nf
│   ├── bwa.nf
│   ├── samtools.nf
│   ├── gatk.nf
│   └── validate_vcf.nf
│
├── scripts/
│   └── validate_vcf.py
│
├── test_data/
│   └── variant_calling/
│       ├── expected/
│       ├── fastq/
│       ├── negative/
│       └── reference/
│
└── docs/
```

Generated results and Nextflow execution files are excluded from Git through `.gitignore`.

---

## Requirements

The local development environment uses:

| Component | Version |
|---|---|
| Operating System | Ubuntu through WSL2 |
| Nextflow | 26.10.2 |
| Java | 21 |
| Docker | 29.7.2 |
| Python | 3.12 |
| Workflow Language | Nextflow DSL2 |

Docker provides isolated software environments for individual workflow processes.

---

## Installation and Execution

Clone the repository

```bash
git clone https://github.com/KKUMI-303/CloudNGS.git
cd CloudNGS
```

Run the variant-calling workflow:

```bash
nextflow run main.nf -profile local,docker
```

### Supplying Custom Inputs

The workflow supports command-line parameter overrides.

Example:

```bash
nextflow run main.nf \
    -profile local,docker \
    --sample_id sample_01 \
    --reads1 data/sample_01_R1.fastq.gz \
    --reads2 data/sample_01_R2.fastq.gz \
    --reference reference/genome.fa \
    --reference_fai reference/genome.fa.fai \
    --reference_dict reference/genome.dict
```

The reference genome must have its associated FASTA index, sequence dictionary and BWA index files available.

### Workflow Parameters

| Parameter | Description |
|---|---|
| `sample_id` | Sample identifier |
| `reads1` | Forward FASTQ file |
| `reads2` | Reverse FASTQ file |
| `reference` | Reference genome in FASTA format |
| `reference_fai` | FASTA index |
| `reference_dict` | GATK sequence dictionary |
| `expected_vcf` | Expected variants for validation |
| `validate` | Enable or disable VCF validation |

---

## Quality Control

FastQC performs quality assessment on the input sequencing reads.

MultiQC aggregates the resulting FastQC reports into a consolidated HTML report.

The report is generated at:

```text
results/variant_calling/multiqc/multiqc_report.html
```

---

## Automated Variant Validation

CloudNGS includes a Python-based VCF validation script.

The validator compares the observed variants against an expected VCF dataset.

Validation includes:

- Identification of missing variants.
- Identification of unexpected variants.
- Counting successfully recovered variants.
- Reporting validation success or failure.

The current benchmark dataset contains five expected E. coli variants.

Enable validation:

```bash
nextflow run main.nf -profile local,docker --validate true
```

Disable validation:

```bash
nextflow run main.nf -profile local,docker --validate false
```

---

## Testing

The variant-calling workflow has undergone local execution and input-validation testing.

Completed tests include:

- Successful end-to-end workflow execution.
- Successful execution of all containerized processes.
- Reference genome validation.
- Missing FASTA index detection.
- Missing BWA index detection.
- Missing sequence dictionary detection.
- Positive VCF validation.
- Optional validation execution.
- MultiQC report generation.

Further negative testing and expanded validation are planned.

---

## Reproducibility and Configuration

CloudNGS uses Nextflow DSL2 to organize workflow execution into independent, reusable processes.

Docker containers provide consistent software environments, while centralized Nextflow configuration files manage process resources and execution profiles.

The project is designed to support reproducible execution across local and cloud environments.

---

## Future Development Roadmap

### Stage 1: Local Bioinformatics Workflows

- Complete and document variant calling.
- Expand negative testing.
- Improve workflow parameterization.
- Develop the RNA-seq pipeline.
- Implement automated RNA-seq validation.
- Standardize containerization and resource management.

### Stage 2: AWS Infrastructure

- Configure AWS CLI.
- Establish IAM permissions and roles.
- Introduce Amazon S3 for input and output storage.
- Configure Amazon EC2 compute infrastructure.
- Develop Nextflow AWS execution profiles.

### Stage 3: CloudNGS Platform

- Integrate both bioinformatics workflows.
- Establish reproducible cloud execution.
- Improve scalability and resource management.
- Develop a modular platform for running bioinformatics workflows locally and in AWS.

---

## Project Vision

CloudNGS aims to provide a reproducible, modular and scalable bioinformatics platform that bridges local bioinformatics development with cloud-based computational infrastructure.

**Built with Nextflow, Docker, Python and AWS.**
