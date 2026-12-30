#!/usr/bin/env bash
set -euo pipefail

mode="${1:-all}"
ref=/opt/snippy/share/testdata/ref.fa
ctgs1=/opt/snippy/share/testdata/ctgs1.fa
ctgs2=/opt/snippy/share/testdata/ctgs2.fa

# Never reuse host names or a previous test's results, even on the same SIF.
tmp="$(mktemp -d /tmp/taf-snippy.XXXXXXXX)"
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp" TMPDIR="$tmp"
cd "$tmp"

run_helpers() {
  local exe
  for exe in snippy snippy-core snippy-clean_full_aln snippy-fasta_to_bed \
             snippy-vcf_extract_subs snippy-vcf_report snippy-vcf_to_tab; do
    "$exe" --version | grep -Fx "$exe 5.0.0" >/dev/null
  done
  snippy --help 2>&1 | grep -F -- '--all-files' >/dev/null
  snippy-multi --help 2>&1 | grep -F 'ISOLATES' >/dev/null
  for exe in snippy snippy-core; do
    "$exe" --check 2>&1 | grep -F 'Dependencies look good!' >/dev/null
  done
  printf '>s1\nACGTNnX-\n' > input.aln
  snippy-clean_full_aln input.aln > clean.aln
  grep -Fx 'ACGTNNN-' clean.aln >/dev/null
  snippy-fasta_to_bed input.aln > masks.bed
  printf 's1\t4\t6\ns1\t7\t8\n' > expected.bed
  cmp expected.bed masks.bed
  minimap2 --version >/dev/null
  bedtools --version | grep -F 'bedtools' >/dev/null
  coresnpfilter --version | grep -F '0.2.1' >/dev/null
  snp-sites -V 2>&1 | grep -F 'snp-sites' >/dev/null
  any2fasta -h > any2fasta.help 2>&1 || test "$?" = 1
  grep -Ei 'any2fasta|usage|name' any2fasta.help >/dev/null
}

run_one() {
  local ctgs="$1"
  local outdir="$2"
  local prefix="$3"
  if ! snippy \
    --cpus 1 --ram 1 \
    --all-files \
    --outdir "$outdir" \
    --prefix "$prefix" \
    --ref "$ref" \
    --ctgs "$ctgs" \
    --mincov 2 \
    --minfrac 0.8 \
    --minqual 10 \
    >"$outdir.stdout" 2>"$outdir.stderr"; then
    cat "$outdir.stdout" >&2 || true
    cat "$outdir.stderr" >&2 || true
    find "$(dirname "$outdir")" -maxdepth 3 -type f -print >&2 || true
    cat "$outdir/${prefix}.log" >&2 || true
    return 1
  fi
  test -s "$outdir/${prefix}.vcf"
  test -s "$outdir/${prefix}.tab"
  test -s "$outdir/${prefix}.consensus.fa"
  test -s "$outdir/${prefix}.bam"
  test -s "$outdir/${prefix}.bam.bai"
  samtools quickcheck "$outdir/${prefix}.bam"
  bcftools view -h "$outdir/${prefix}.vcf.gz" | grep -F '#CHROM' >/dev/null
  grep -F "freebayes" "$outdir/${prefix}.log" >/dev/null
  awk 'BEGIN{n=0} NR>1{n++} END{exit (n<1)}' "$outdir/${prefix}.tab"
}

run_ctgs() {
  run_one "$ctgs1" "$tmp/out1" snps
  grep -F "ref" "$tmp/out1/snps.vcf" >/dev/null
}

run_core() {
  run_one "$ctgs1" "$tmp/sample1" snps
  run_one "$ctgs2" "$tmp/sample2" snps
  if ! snippy-core --ref "$ref" --prefix "$tmp/core" "$tmp/sample1" "$tmp/sample2" >"$tmp/core.stdout" 2>"$tmp/core.stderr"; then
    cat "$tmp/core.stdout" >&2 || true
    cat "$tmp/core.stderr" >&2 || true
    find "$tmp" -maxdepth 3 -type f -print >&2 || true
    return 1
  fi
  test -s "$tmp/core.full.aln"
  test -s "$tmp/core.aln"
  test -s "$tmp/core.txt"
  grep -F "sample1" "$tmp/core.txt" >/dev/null
  grep -F "sample2" "$tmp/core.txt" >/dev/null
}

case "$mode" in
  helpers) run_helpers ;;
  ctgs) run_ctgs ;;
  core) run_core ;;
  all) run_helpers; run_ctgs; run_core ;;
  *) echo "unknown smoke mode: $mode" >&2; exit 2 ;;
esac
echo "snippy smoke passed ($mode)"
