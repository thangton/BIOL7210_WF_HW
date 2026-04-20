#!/usr/bin/env python3
"""
Generate a small synthetic test dataset for the Nextflow workflow.
- Reference: 10,000 bp pseudorandom bacterial-like sequence
- Reads: 1,000 paired-end read pairs (150 bp), ~15x coverage
- A few SNPs introduced so downstream tools have meaningful variation

Deterministic (seeded) — same output every time.
"""
import gzip
import os
import random

random.seed(42)

OUT_DIR = "test_data"
REF_LEN = 10_000
N_PAIRS = 1_000
READ_LEN = 150
FRAG_MEAN = 350
FRAG_SD = 40
QUAL = "I" * READ_LEN  # Phred 40

# ---------- Reference ----------
# Bacterial-like GC content (~50%)
ref_bases = ''.join(random.choices("ACGT", k=REF_LEN))
ref_path = os.path.join(OUT_DIR, "reference.fasta")
os.makedirs(OUT_DIR, exist_ok=True)
with open(ref_path, "w") as f:
    f.write(">test_contig len=10000\n")
    for i in range(0, REF_LEN, 70):
        f.write(ref_bases[i:i+70] + "\n")
print(f"Wrote {ref_path} ({REF_LEN} bp)")

# ---------- Variant template ----------
# Introduce a handful of SNPs so reads carry real differences from reference
variant_bases = list(ref_bases)
snp_positions = random.sample(range(500, REF_LEN - 500), 20)
for pos in snp_positions:
    original = variant_bases[pos]
    alt = random.choice([b for b in "ACGT" if b != original])
    variant_bases[pos] = alt
variant_bases = ''.join(variant_bases)

# ---------- Paired-end reads ----------
COMP = {'A': 'T', 'T': 'A', 'C': 'G', 'G': 'C', 'N': 'N'}
def revcomp(s): return ''.join(COMP[b] for b in reversed(s))

def add_errors(seq, err_rate=0.001):
    """Introduce rare sequencing errors."""
    out = []
    for b in seq:
        if random.random() < err_rate:
            out.append(random.choice([x for x in "ACGT" if x != b]))
        else:
            out.append(b)
    return ''.join(out)

os.makedirs(os.path.join(OUT_DIR, "reads"), exist_ok=True)
r1_path = os.path.join(OUT_DIR, "reads", "ecoli_R1.fastq.gz")
r2_path = os.path.join(OUT_DIR, "reads", "ecoli_R2.fastq.gz")

with gzip.open(r1_path, "wt") as f1, gzip.open(r2_path, "wt") as f2:
    for i in range(N_PAIRS):
        frag_len = max(READ_LEN * 2 + 20,
                       int(random.gauss(FRAG_MEAN, FRAG_SD)))
        max_start = REF_LEN - frag_len
        if max_start <= 0:
            continue
        start = random.randint(0, max_start)
        fragment = variant_bases[start:start + frag_len]

        r1 = add_errors(fragment[:READ_LEN])
        r2 = add_errors(revcomp(fragment[-READ_LEN:]))

        rid = f"read_{i:05d}"
        f1.write(f"@{rid}/1\n{r1}\n+\n{QUAL}\n")
        f2.write(f"@{rid}/2\n{r2}\n+\n{QUAL}\n")

print(f"Wrote {r1_path} and {r2_path} ({N_PAIRS} read pairs, {READ_LEN} bp)")
print(f"Expected coverage: ~{(N_PAIRS * READ_LEN * 2) / REF_LEN:.1f}x")
