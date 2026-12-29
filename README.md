# Snippy

Snippy summarizes sequence variants and provides core genome alignment tools.

> If you use TAFFISH in your research, please [cite the TAFFISH paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `snippy` · `4.6.0-r1` · [Upstream](https://github.com/tseemann/snippy) · [TAFFISH Hub](https://taffish.github.io/en/apps/snippy/4.6.0-r1/)

**[Installation](#installation) · [Data and Databases](#data-and-databases) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`.

```sh
taf update
taf install snippy 4.6.0-r1
```

## Data and Databases

### Databases and Runtime Data

Snippy does not require a pre-downloaded external database for normal variant
calling. When annotation is available in the reference, Snippy builds a
temporary snpEff database from that reference inside the run output/work area.

The app does not download reference genomes, read data, snpEff databases, or
other production resources during normal runs or smoke tests. Users should
provide references and reads explicitly and record their reference source and
version in analysis provenance.

## Quick Start

Check the dependencies visible to the packaged executable.

```sh
taf-snippy-v4.6.0-r1 snippy --check
```

Read the status and any missing-resource notices in the terminal.

## Usage

### Basic Usage

The default upstream command is `snippy`:

```sh
taf-snippy -- --cpus 8 --outdir sample1 --ref ref.gbk --R1 reads_R1.fq.gz --R2 reads_R2.fq.gz
taf-snippy -- --cpus 8 --outdir sample1 --ref ref.fa --ctgs contigs.fa
```

Because this is a command-mode TAFFISH tool, packaged helper commands can be
called explicitly:

```sh
taf-snippy snippy --check
taf-snippy snippy-core --ref ref.fa sample1 sample2 sample3
taf-snippy snippy-multi samples.tsv --ref ref.fa --cpus 8 > run-snippy.sh
taf-snippy snippy-vcf_report sample1/snps.vcf > sample1.html
taf-snippy snippy-clean_full_aln < core.full.aln > core.clean.full.aln
```

Use `taf-snippy -- ...` when passing option-leading arguments to the default
`snippy` command. For helper executables, prefer the explicit command form
shown above.

### TAFFISH help

```sh
taf-snippy-v4.6.0-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/snippy/4.6.0-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

### Inputs

Snippy expects a reference genome and one sample input per run. Common input
modes are:

- paired-end reads with `--R1` and `--R2`
- single-end reads with `--se`
- assembled contigs with `--ctgs`
- subsampled reads with upstream options such as `--subsample`

The reference can be FASTA, GenBank, EMBL, or a GFF+FASTA combination accepted
by upstream Snippy. GenBank/EMBL/GFF-style annotated references allow Snippy to
annotate effects through a temporary snpEff database generated for that run.
Plain FASTA references still support variant calling and consensus output, but
do not provide gene/effect annotation.

`snippy-core` consumes completed Snippy output directories, not raw FASTQ files.

### Outputs

Each `snippy` run writes one output directory. Important outputs include:

- `snps.vcf`, `snps.vcf.gz`, and index files for variant calls
- `snps.tab` and `snps.csv` for tabular variant summaries
- `snps.html` for an HTML variant report
- `snps.bam` and `snps.bam.bai` for read alignments
- `snps.consensus.fa`, `snps.aligned.fa`, and substitution-only consensus files
- `snps.log` for the command log and provenance

`snippy-core` writes core/full alignments and tabular summaries from multiple
Snippy result directories. These files can be used by downstream tree-building
or alignment-cleaning tools.

## Technical Details

Release: [v4.6.0-r1](https://github.com/taffish/snippy/tree/v4.6.0-r1) · [Package manifest](https://github.com/taffish/snippy/blob/e6269211112df6f302cfd63c8b447069fe1876be/taffish.toml) · Image: `ghcr.io/taffish/snippy:4.6.0-r1`

<details>
<summary>Package overview</summary>

`taf-snippy` packages Snippy `4.6.0`, a command-line tool for rapid haploid
variant calling against a close reference and for building core SNP alignments
from multiple Snippy runs.

This app provides Snippy itself, companion commands such as `snippy-core` and
`snippy-multi`, and the upstream runtime dependency stack used by the Snippy
workflow.

</details>

<details>
<summary>Package Identity</summary>

- name: `snippy`
- command: `taf-snippy`
- TAFFISH version: `4.6.0-r1`
- kind: `tool`
- container: `ghcr.io/taffish/snippy:4.6.0-r1`
- native platforms: `linux/amd64`
- upstream: Snippy `4.6.0`
- upstream source: <https://github.com/tseemann/snippy>
- upstream release: <https://github.com/tseemann/snippy/releases/tag/v4.6.0>
- runtime install source: `bioconda::snippy=4.6.0`
- upstream license: `GPL-2.0-only`

The image is declared as `linux/amd64` because the Snippy 4.6.0 stack includes
Linux binary-oriented helper tooling. The TAFFISH wrapper requests amd64 mode
for Docker and Podman, so arm64 hosts can still run it through backend
emulation when that backend supports it.

</details>

<details>
<summary>Installation notes and alternatives</summary>

```sh
taf install snippy
```

Then run:

```sh
taf-snippy --help
taf-snippy snippy --help
taf-snippy snippy --version
taf-snippy snippy --check
```

</details>

<details>
<summary>Container Contents</summary>

The runtime contains the Snippy commands plus the helper tools checked by
upstream `snippy --check`:

- `snippy`, `snippy-core`, `snippy-multi`, `snippy-clean_full_aln`,
  `snippy-vcf_report`, `snippy-vcf_to_tab`
- `bwa`, `samtools`, `bcftools`, `freebayes`, `freebayes-parallel`
- `vcfstreamsort`, `vcfuniq`, `vcffirstheader`, `vt`
- `snpEff`, Java, `samclip`, `seqtk`, GNU parallel
- `minimap2`, `bedtools`, `snp-sites`, `any2fasta`
- Perl, BioPerl, and shell utilities needed by the upstream scripts

The image also stores the conda package list under `/opt/snippy/share/doc/` for
audit and debugging.

</details>

<details>
<summary>Scope and Boundaries</summary>

This app supports the upstream Snippy command-line workflow:

- one-sample haploid SNP/indel calling against a close reference
- paired-end, single-end, and contig input modes supported by upstream Snippy
- annotated or unannotated reference inputs
- core SNP alignment generation through `snippy-core`
- batch script generation through `snippy-multi`
- explicit use of packaged helper commands when needed

This app does not:

- call diploid genotypes
- replace GATK, DeepVariant, FreeBayes workflows for eukaryotic diploid samples,
  or structural variant callers
- infer recombination, population structure, or a final phylogeny by itself
- provide reference genomes or database downloads
- guarantee biological correctness for distant references, mixed samples, or
  low-quality assemblies

Snippy is most appropriate for microbial or other haploid/small-genome analyses
where samples are close enough to a chosen reference for read mapping and
variant calling to be meaningful.

</details>

<details>
<summary>Platform Notes</summary>

The image is built for `linux/amd64`. On an arm64 workstation, Docker or Podman
may run the image through amd64 emulation. The wrapper encodes this platform
request for Docker and Podman. Apptainer users should run on an amd64-capable
environment or provide an equivalent compatible image execution setup.

</details>

<details>
<summary>Testing</summary>

The smoke test covers:

- TAFFISH metadata parsing through `taf check`
- Snippy version binding and `snippy --check`
- command availability for Snippy companion commands and hidden helper tools
- a real offline `snippy --ctgs` run on a tiny reference/contig fixture
- a two-sample offline `snippy-core` run from generated Snippy output folders
- dynamic-library checks for key compiled helpers

Smoke tests are offline and self-contained. They do not replace full scientific
validation on production datasets or benchmark Snippy sensitivity/specificity.

</details>

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: GPL-2.0-only.

The TAFFISH app packaging code and documentation are licensed as Apache-2.0.
The upstream Snippy software is GPL-2.0-only. Runtime dependencies keep their
own upstream and package licenses.

See the upstream project for citation and usage guidance:

- Snippy: <https://github.com/tseemann/snippy>
- upstream release: <https://github.com/tseemann/snippy/releases/tag/v4.6.0>
- Bioconda package record: <https://bioconda.github.io/recipes/snippy/README.html>

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
