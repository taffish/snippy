snippy 4.6.0-r1

Rapid haploid variant calling and core genome alignment.

Usage:
  taf-snippy snippy --help
  taf-snippy snippy --version
  taf-snippy snippy --check
  taf-snippy -- --cpus 8 --outdir sample1 --ref ref.gbk --R1 reads_R1.fq.gz --R2 reads_R2.fq.gz
  taf-snippy -- --cpus 8 --outdir sample1 --ref ref.fa --ctgs contigs.fa
  taf-snippy snippy-core --ref ref.fa sample1 sample2 sample3
  taf-snippy snippy-multi samples.tsv --ref ref.fa --cpus 8 > run-snippy.sh

Bundled commands:
  snippy                 Run one Snippy variant-calling job.
  snippy-core            Build a core SNP alignment from Snippy outputs.
  snippy-multi           Generate a shell script for many Snippy samples.
  snippy-clean_full_aln  Clean full alignments before downstream phylogeny.
  snippy-vcf_report      Convert Snippy VCF calls into an HTML report.
  snippy-vcf_to_tab      Convert Snippy VCF records into tabular calls.

Common input modes:
  --R1/--R2              Paired-end reads.
  --se                   Single-end reads.
  --ctgs                 Assembled contigs; Snippy shreds them into pseudo reads.
  --ref                  Reference FASTA, GenBank, EMBL, or GFF+FASTA.

Output:
  Snippy writes one output directory per sample, including VCF, TAB, BAM,
  consensus FASTA, aligned FASTA, logs, and intermediate filtered VCF files.
  snippy-core consumes Snippy output directories and writes core/full alignments
  plus tabular summaries.

Runtime notes:
  This image contains Snippy plus bwa, samtools, bcftools, freebayes, vcflib,
  vt, snpEff, samclip, seqtk, GNU parallel, minimap2, bedtools, snp-sites,
  any2fasta, Java, Perl, and BioPerl. No external database is bundled or
  required for basic Snippy runs. When annotated references are supplied, Snippy
  builds its temporary snpEff database inside the output/work directory.

Platform:
  The container is built for linux/amd64. Docker and Podman runs request amd64
  automatically, so arm64 hosts can use backend emulation when available.

Scope:
  Snippy is intended for rapid haploid microbial/small-genome SNP calling
  against a close reference. It is not a diploid variant caller, structural
  variant caller, pan-genome method, or full phylogeny pipeline.
