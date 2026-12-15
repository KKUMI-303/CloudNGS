
#!/usr/bin/env python3

import argparse
import sys
from pathlib import Path


def read_variants(vcf_file):
    """Read VCF variants as chromosome, position, REF and ALT."""

    variants = set()

    with open(vcf_file) as handle:
        for line_number, line in enumerate(handle, start=1):

            if line.startswith("#") or not line.strip():
                continue

            fields = line.rstrip().split("\t")

            if len(fields) < 5:
                raise ValueError(
                    f"Invalid VCF record at line {line_number}"
                )

            chrom, pos, _, ref, alt = fields[:5]

            variants.add((chrom, int(pos), ref, alt))

    return variants


def main():

    parser = argparse.ArgumentParser(
        description="Validate GATK variants against an expected VCF."
    )

    project_dir = Path(__file__).resolve().parent.parent

    parser.add_argument(
        "--expected",
        type=Path,
        default=project_dir / "test_data/variant_calling/expected/expected.vcf"
    )

    parser.add_argument(
        "--observed",
        type=Path,
        default=project_dir / "results/variant_calling/gatk/ci_samples.raw.vcf"
    )

    args = parser.parse_args()

    expected = read_variants(args.expected)
    observed = read_variants(args.observed)

    missing = expected - observed
    unexpected = observed - expected

    recovered = len(expected) - len(missing)

    print("\nCloudNGS VCF Validation")
    print("-----------------------")

    print(f"Expected variants:   {len(expected)}")
    print(f"Observed variants:   {len(observed)}")
    print(f"Recovered variants:  {recovered}")
    print(f"Missing variants:    {len(missing)}")
    print(f"Unexpected variants: {len(unexpected)}")

    if missing:
        print("\nMissing variants:")

        for variant in sorted(missing):
            print(*variant)

    if unexpected:
        print("\nUnexpected variants:")

        for variant in sorted(unexpected):
            print(*variant)

    if missing or unexpected:
        print("\nVALIDATION: FAIL")
        return 1

    print("\nVALIDATION: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
