#!/usr/bin/env bash
#
# generate_test_data.sh
#
# Documents how the test_data/ contents were produced.
# You do NOT need to run this — the files are already committed.
# This is here purely for transparency and reproducibility.
#
# Sources (not from previous BIOL7210 course material):
#   - Reference: E. coli K-12 MG1655 genome fragment (RefSeq NC_000913.3), first 20 kb
#   - Reads:     SRR accession subset (paired-end Illumina), 2000 read pairs
#
# Dependencies (only if regenerating):
#   - samtools, curl, seqkit (or head/gzip for simple cases)
#   - sra-tools (fastq-dump or fasterq-dump) if pulling fresh from SRA

set -euo pipefail

OUT=test_data
mkdir -p "${OUT}/reads"

echo "[1/3] Fetching small reference (E. coli K-12 MG1655, first 20 kb)..."
# NCBI E-utilities: retrieve first 20 kb of NC_000913.3
curl -s "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=NC_000913.3&rettype=fasta&retmode=text&seq_start=1&seq_stop=20000" \
    > "${OUT}/reference.fasta"

echo "[2/3] Fetching small paired-end FASTQs from SRA..."
# Pick any small E. coli run; subsample to 2000 reads for speed.
# Example accession (replace as needed): SRR13957121
ACC="SRR13957121"
fasterq-dump --split-files --outdir "${OUT}/reads" "${ACC}"
seqkit head -n 2000 "${OUT}/reads/${ACC}_1.fastq" | gzip > "${OUT}/reads/ecoli_R1.fastq.gz"
seqkit head -n 2000 "${OUT}/reads/${ACC}_2.fastq" | gzip > "${OUT}/reads/ecoli_R2.fastq.gz"
rm -f "${OUT}/reads/${ACC}_"*.fastq

echo "[3/3] Done. Test files:"
ls -lh "${OUT}"/reference.fasta "${OUT}"/reads/*.fastq.gz
