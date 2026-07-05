#!/usr/bin/env bash
set -euo pipefail

mode="${1:-all}"
ref=/opt/snippy/share/testdata/ref.fa
ctgs1=/opt/snippy/share/testdata/ctgs1.fa
ctgs2=/opt/snippy/share/testdata/ctgs2.fa

run_helpers() {
  snippy --version 2>&1 | grep -Fx "snippy 4.6.0" >/dev/null
  snippy --help 2>&1 | grep -F "SYNOPSIS" >/dev/null
  snippy-core --help >/tmp/snippy-core.help 2>&1 || true
  test -s /tmp/snippy-core.help
  grep -Ei "snippy-core|core|usage|synopsis" /tmp/snippy-core.help >/dev/null
  snippy-multi --help >/tmp/snippy-multi.help 2>&1 || true
  test -s /tmp/snippy-multi.help
  grep -Ei "snippy-multi|usage|synopsis" /tmp/snippy-multi.help >/dev/null
  printf ">s1\nACGTNN--\n" >/tmp/snippy-clean.in.aln
  snippy-clean_full_aln /tmp/snippy-clean.in.aln >/tmp/snippy-clean.out.aln
  grep -F ">s1" /tmp/snippy-clean.out.aln >/dev/null
  snippy-vcf_report --help >/tmp/snippy-vcf_report.help 2>&1 || true
  test -s /tmp/snippy-vcf_report.help
  grep -Ei "snippy-vcf_report|vcf|usage|synopsis" /tmp/snippy-vcf_report.help >/dev/null
  command -v snippy-vcf_to_tab >/dev/null
  command -v freebayes-parallel >/dev/null
  command -v fasta_generate_regions.py >/dev/null
  command -v vcfstreamsort >/dev/null
  command -v vcfuniq >/dev/null
  command -v vcffirstheader >/dev/null
  minimap2 --version >/dev/null
  bedtools --version 2>&1 | grep -F "bedtools" >/dev/null
  snp-sites -V 2>&1 | grep -F "snp-sites" >/dev/null
  any2fasta -h >/tmp/any2fasta.help 2>&1 || true
  test -s /tmp/any2fasta.help
  grep -Ei "any2fasta|usage|name" /tmp/any2fasta.help >/dev/null
  rm -f /tmp/snippy-core.help /tmp/snippy-multi.help /tmp/snippy-vcf_report.help /tmp/any2fasta.help /tmp/snippy-clean.in.aln /tmp/snippy-clean.out.aln
}

run_one() {
  local ctgs="$1"
  local outdir="$2"
  local prefix="$3"
  if ! snippy \
    --cpus 1 \
    --force \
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
  grep -F "freebayes" "$outdir/${prefix}.log" >/dev/null
  awk 'BEGIN{n=0} NR>1{n++} END{exit (n<1)}' "$outdir/${prefix}.tab"
}

run_ctgs() {
  local tmp
  tmp="$(mktemp -d /tmp/taf-snippy-ctgs.XXXXXX)"
  trap 'rm -rf "$tmp"' RETURN
  run_one "$ctgs1" "$tmp/out1" snps
  grep -F "ref" "$tmp/out1/snps.vcf" >/dev/null
}

run_core() {
  local tmp
  tmp="$(mktemp -d /tmp/taf-snippy-core.XXXXXX)"
  trap 'rm -rf "$tmp"' RETURN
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
