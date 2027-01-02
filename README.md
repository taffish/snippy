# Snippy

Snippy calls haploid variants from reads or contigs and builds core genome
alignments from results that share a reference.

Snippy is developed by the [Snippy project](https://github.com/tseemann/snippy/tree/v5.1.0). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `snippy` · `5.1.0-r1`

📖 **Usage guide** — See how to install and use this version on [TAFFISH Hub](https://taffish.github.io/en/apps/snippy/5.1.0-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/snippy) and [GHCR](https://github.com/taffish/snippy/pkgs/container/snippy).

**[Installation](#installation) · [Data and Databases](#data-and-databases) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

Snippy 5.1.0 defaults to `snippy`. Companion tools cover alignment cleanup and variant reports.

- `snippy-core` combines results and `snippy-clean_full_aln` cleans a full alignment. `snippy-multi` prints shell commands for review.
- VCF utilities include `snippy-vcf_report`, `snippy-vcf_to_tab` and `snippy-vcf_extract_subs` for reports, tabular exports and substitutions.

Use fresh directories and prefixes. The `--force` option can overwrite matching files in an existing output directory, and `--cleanup` can remove BAM, raw VCF and index files even with `--all-files`.

The `snippy-fasta_to_bed` converter writes BED intervals. Its `--outfile` option can truncate an existing file before the input is checked.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare Docker, Podman or Apptainer. Use Apptainer on compatible Linux.

Docker and Podman use the native `linux/amd64` or `linux/arm64` image.
This release removes the forced amd64 selection in version 5.0.0-r1.
The Apptainer checks use native Linux amd64.

Update your personal index and install this version. You need
network access to fetch the index, package and container image. Once the
image or SIF is ready locally, the file examples need no network access.

```sh
taf update
taf install snippy 5.1.0-r1
```

Confirm that `taf-snippy-v5.1.0-r1 --version` reports the package version
`5.1.0-r1`. The upstream program version is `5.1.0`.

## Data and Databases

Provide your own local files under the working directory or home, which the
launcher binds into the container. Record their versions and checksums. An
external reference database is unnecessary. Snippy can create a local snpEff
database under the result's `reference/` directory when suitable GenBank or
EMBL features are present. Plain FASTA does not supply those features.
`snippy --ref` rejects GFF with an embedded FASTA section. The older package
description included that format in error.

## Quick Start

Check the dependencies of `snippy` and `snippy-core` in a fresh, writable
directory. These checks need the container but no input files.

```sh
taf-snippy-v5.1.0-r1 snippy --check
taf-snippy-v5.1.0-r1 snippy-core --check
```

Look for `Dependencies look good!` at the end of **each** check on standard
error. Both commands should exit 0 with empty standard output.

### Protect inputs and previous results

- Start in a new, writable directory with disposable copies of inputs.
  Store backups outside the work area. Use fresh paths for directories,
  prefixes, shell redirections and helper outputs. Check permissions inside
  the selected backend. Use simple names without spaces or shell punctuation.
- **Avoid `snippy --force`.** An existing output folder normally stops the
  run. Forced reuse can replace matching files and leave stale results.
  If `--reference` points to `reference/ref.fa` inside the reused
  `--outdir`, Snippy can empty the original reference and leave an empty
  `reference/ref.gff` before exiting with status 2. Use a fresh output
  directory and keep independent copies of all inputs outside it.
  Version 5.1.0 checks that the output path is a directory and stops if it
  cannot enter it. Verify the actual output path, links, log and input
  checksums. Restore damaged inputs from backup, isolate partial results
  and retry in a new directory.
- **Give `snippy-core` a new `--prefix`.** It can write `PREFIX.ref.fa`
  before detecting a missing or duplicate result directory and returning 2.
  If `PREFIX.ref.fa` is the same file as the `--ref` input, `snippy-core`
  can empty the original reference before exiting with status 2. Check
  the input directories and files first. Keep all output paths separate
  from the reference. Verify its checksum after the run and restore a
  fresh copy from backup if it changed. Use a new prefix on retry.
- Check stderr, exit status and actual records together. A shell opens
  `>` targets before a command runs. Never redirect onto an input. Preserve
  the previous results until the new files pass checks.

Keep the current directory, home and temporary space writable. Snippy uses
temporary sort files, local reference indexes and a command log. A writable
`--tmpdir` must be visible inside the container. GNU Parallel may create
state under the runtime home. Check free space for intermediate files even
when requesting only standard outputs.

Verify host ownership before writing results. On Linux, select a suitable
UID and GID for Docker. With rootless Podman, adding `--userns keep-id`
alone can leave host files read-only for the caller. See [Technical Details](#technical-details).

### Work with two contig files

These short examples use the filenames from the artificial file tests. Use
a fresh workspace containing a copy of `ref.fa`, two contig files named
`ctgs1.fa` and `ctgs2.fa`, and separate backups. Choose a new result name
for every call. The small resource settings here are for tiny test files.
The default memory budget is `--ram 8`. Check the available memory and
run log. A low memory limit can cause a sort allocation error.

The examples use new directories `one` and `two`, the default `core` prefix
and a fresh `clean.aln`. Check that these names and the `core.*` outputs are
unused. Verify each result before continuing. In particular, check that
`core.full.aln` is readable. `snippy-clean_full_aln` can return 0 with
empty output if the file is missing.

```sh
taf-snippy-v5.1.0-r1 -- --cpus 1 --ram 1 --outdir one --ref ref.fa --ctgs ctgs1.fa
taf-snippy-v5.1.0-r1 snippy --cpus 1 --ram 1 --outdir two --ref ref.fa --ctgs ctgs2.fa --all-files
taf-snippy-v5.1.0-r1 snippy-core --ref ref.fa one two
taf-snippy-v5.1.0-r1 snippy-clean_full_aln core.full.aln > clean.aln
```

Inspect the logs in `one` and `two`, the names in `core.txt` and the records
in `core.full.aln`, `core.aln` and `clean.aln`. See [Inputs and Outputs](#inputs-and-outputs) for the file checks and changes in Snippy 5.

## Usage

### Help and version

The first command shows launcher help, the second shows Snippy options
and the third prints the upstream version.

```sh
taf-snippy-v5.1.0-r1 --help
taf-snippy-v5.1.0-r1 -- --help
taf-snippy-v5.1.0-r1 snippy --version
```

Use `--` to end launcher option parsing before options for the default
program, `snippy`. Command dispatch still applies. To select another
executable, put its name immediately after `taf-snippy-v5.1.0-r1`. Some
native helper programs print their usage and return 1 for `--help`.

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/snippy/5.1.0-r1/) for package help and the usage guide.

### Preview sample commands

Use the local `ref.fa` above and a separate tab-separated `samples.tsv`
with one ID, one input path and an optional second path per row. Choose
an unused name for `preview.txt`.

```sh
taf-snippy-v5.1.0-r1 snippy-multi samples.tsv --ref ref.fa --cpus 1 --ram 1 > preview.txt
```

Review the generated shell commands, IDs, mounts and absolute input paths
in `preview.txt` before use. This example prints commands without running them.
In 5.1.0, the last command refers to `reference/ref.fa` under the first
ID in sorted order. The printed commands use paths inside the container.

### Inspect alignment intervals

Use a separate FASTA alignment named `input.aln` and a fresh `mask.txt`.
Check readability first. `--outfile` can truncate a destination before a
missing input fails. Omitting all input names can still return 0.
If `--outfile` points to an input, `snippy-fasta_to_bed` can empty the
original input and exit 0. Use a new file for `--outfile` or `>`. Check
the input checksum afterward and restore a fresh copy from backup if
it changed.

```sh
taf-snippy-v5.1.0-r1 snippy-fasta_to_bed input.aln > mask.txt
```

Check the intervals in `mask.txt`.

### Inspect VCF outputs and reports

The following examples need the completed `one` directory above. Choose
unused output names.

The three VCF helpers and `snippy-clean_full_aln` can exit 0 on a missing
input with empty or header-only output. Check each file's readability first,
inspect stderr and verify expected records. A valid empty result is possible.
From a standard result folder, `snippy-vcf_report --auto` and
`snippy-vcf_to_tab --auto` select default file names. Use explicit paths
for custom prefixes.

**Check both indexes before using `snippy-vcf_report`.** With records to
display, the helper can write a missing `.fai` next to its FASTA reference.
If that directory is unwritable, it can print a permissions error and exit
0 with an incorrect report. An existing `.fai` from a differently
wrapped copy of the same reference can silently give wrong text of the
same length, even in a read-only directory. A missing or corrupt BAM index
can leave a partial report before exit 1. With no records to display,
empty output can occur without any attempt to create the FASTA index.

In a test with artificial files, all three HTML reports contained 4,124
bytes. Compared with the verified report, 1,739 bytes differed when the
FASTA index could not be created and 1,342 differed with the wrong index.
Exit status and file length alone cannot establish correctness.

Use disposable copies with readable indexes for the exact FASTA and BAM.
Keep the FASTA line layout and byte offsets intact. If either file changes,
rebuild its index or restore a verified matching pair before use. Check
stderr, exit status and the complete report against the original inputs.
Discard suspect or partial files and retry with fresh output names.
Restoring matching indexes reproduced the full reference report, including
when the FASTA directory was read-only.

```sh
taf-snippy-v5.1.0-r1 snippy-vcf_extract_subs one/snps.vcf > subs.vcf
taf-snippy-v5.1.0-r1 snippy-vcf_to_tab --vcf one/snps.vcf --ref one/reference/ref.fa > calls.tsv
taf-snippy-v5.1.0-r1 snippy-vcf_report --vcf one/snps.vcf --ref one/reference/ref.fa --bam one/snps.bam --html --cpus 1 > report.html
```

Check the VCF header and records in `subs.vcf`, the column names and row
count in `calls.tsv` and the complete contents of `report.html`.

## Inputs and Outputs

| Program | Input | What to verify |
| --- | --- | --- |
| `snippy` | One reference and exactly one mode, `--R1` with `--R2`, `--se`, `--peil` for interleaved reads, `--ctgs`, or `--bam` | Confirm the requested result directory, its log, VCF and TAB headers, BAM and index if retained, and aligned FASTA. |
| `snippy-core` | Distinct directory basenames after resolving links with matching `.aligned.fa` and `.vcf` files produced against the same reference | Check names in `core.txt` and records in `core.full.aln` and `core.aln`. It also writes `core.ref.fa`, `core.tab` and `core.vcf`. |
| `snippy-multi` | A tab-separated table with one ID, one input path and an optional second path per row | It prints shell commands and resolves inputs to absolute paths. Check the generated text, IDs, mounts and paths before use. Duplicate IDs fail. |
| `snippy-clean_full_aln` | FASTA alignment file or `-` for stdin | FASTA goes to stdout. The older example with only redirected stdin prints usage and returns 1. |
| `snippy-fasta_to_bed` | FASTA such as the separate `input.aln` example above | Verify the intervals. With `--outfile` the destination can be truncated before a missing file fails. Omitting all input names can still return 0. Check inputs first and write to a new path. |
| `snippy-vcf_extract_subs` | A positional single-sample VCF | Check the VCF header and records. The removed `--ref` option prints usage and can exit 0. Leave it out. |
| `snippy-vcf_to_tab` | `--vcf`, `--ref`, optional `--gff` | Confirm TAB column names and row count. |
| `snippy-vcf_report` | `--vcf`, `--ref`, `--bam` with corresponding indexes | A positional VCF alone fails. Output is text by default. Request `--html` for HTML. |

### Changes in 5.1.0

- `snippy` rejects `--minfrac` outside 0 to 1 and `--subsample` below 1 with
  `--bam` or `--ctgs`. Command failures inside pipelines now stop the run.
  Inspect the log for the first error. Partial files can remain.
- BAM indexes are written during output. With `--bam` the read group is
  replaced. Check the header and the ID, which can be sanitized. The
  aligned FASTA now follows reference order. Extra files such as the
  consensus are generated only with `--all-files`.
- `snippy-core` resolves directory names and updates its summary counts.
  `snippy-vcf_extract_subs` allows missing trailing sample fields.
  `snippy-vcf_to_tab` checks multiple annotation entries for matching IDs.
  Compare headers and records before combining files from different versions.

### Output files in version 5

The standard `snps` prefix gives `.vcf`, `.tab`, `.bam`, `.bam.bai`,
`.raw.vcf`, `.aligned.fa` and `.log`. Expect reference files and links in
the result folder. `--all-files` keeps extra outputs such as compressed VCF
and its index, consensus FASTA, filtered VCF, CSV, HTML, TXT, BED and GFF.
`--cleanup` can still remove the BAM, its index, raw VCF, consensus files,
compressed VCF and reference indexes. Preserve required files before any
cleanup. Optional `--report` and `--unmapped` add their own files.

Snippy 5 uses zero as the automatic default for `--mincov` and `--minfrac`.
It uses `bcftools norm` and calls `coresnpfilter` from `snippy-core`.
`--fuzzy` defaults to 0.95 and must be greater than zero and at most one.
The legacy `--noref` option is ignored. `--aformat` leaves FASTA output
unchanged. Check the version and settings before comparing old results.

## Technical Details

The wrapper forwards arguments, streams, errors and files to the original
programs. This release keeps the eight command names from `5.0.0-r1`.

<details>
<summary>Backends, platform selection and file ownership</summary>

Docker and Podman now select the host platform. Check for platform
overrides in your own environment when switching from an older release.

| Backend | Local checks |
| --- | --- |
| Docker | Native Linux amd64 and native Linux arm64 on a Mac. On Linux select a suitable UID and GID for writable host results. |
| Podman | Native rootless Linux amd64 and native Linux arm64 on a Mac. The default Linux rootless mapping produced files owned by the caller. Adding `--userns keep-id` alone on the tested system mapped some output to a subordinate UID, leaving it read-only for the caller. Remove that override or verify ownership first. |
| Apptainer | Ordinary Linux amd64 account with a read-only SIF converted from the same Docker archive. |

Run the check for your backend.

```sh
TAFFISH_CONTAINER_BACKEND=docker taf-snippy-v5.1.0-r1 snippy --check
TAFFISH_CONTAINER_BACKEND=podman taf-snippy-v5.1.0-r1 snippy --check
TAFFISH_CONTAINER_BACKEND=apptainer taf-snippy-v5.1.0-r1 snippy --check
```

</details>

<details>
<summary>Package sources, runtime dependencies and testing</summary>

| Item | Value |
| --- | --- |
| Package | `snippy` 5.1.0-r1, tool |
| Command | `taf-snippy`, default program `snippy` |
| Container | `ghcr.io/taffish/snippy:5.1.0-r1` |
| Declared native platforms | `linux/amd64`, `linux/arm64` |
| Source | [tseemann/snippy v5.1.0](https://github.com/tseemann/snippy/tree/49c44ba3dc40a9a5f67757312d500ed37b79d008) |
| Licenses | Apache-2.0 for this wrapper and documentation, GPL-2.0-only for Snippy |

The image installs eight unchanged upstream scripts, their Perl version
module, configuration and license from the tagged commit. See
`docker/upstream.sha256` for file hashes. The image excludes upstream
datasets and production reference files.

Micromamba installs verified archives from conda-forge and Bioconda.
Debian supplies the headless Java 17 runtime. The image keeps BWA, SAMtools,
BCFtools, FreeBayes and its parallel helpers, vcflib, vt, minimap2, bedtools,
snp-sites, snpEff, samclip, seqtk, any2fasta, GNU Parallel, Perl and BioPerl.
The standalone IQ-TREE program mentioned by upstream is outside this package.
No bundled command invokes it.

The existing lock files include 83 Conda packages on amd64 and 81 on
arm64. For example, fastahack is 2016.07.2 on amd64 and 1.0.0 on arm64.
Record the platform and package inventory when comparing environments.

On native Linux amd64 and arm64, direct offline checks covered the combined command
lookup and each image test separately. Docker and Podman also passed
read-only-root probes. Apptainer on amd64 used a read-only SIF. Separate wrapper
runs checked actual host mounts and outputs on all three backends.

Local verification exercised the five input modes, the seven companion
programs, help and dispatch, installed dependencies, output checks, failure
propagation, directory reuse and recovery on artificial files. Native and
wrapped programs showed the same file hazards described above. The image's
offline checks cover command lookup, small helper calls, a single result
and a two-directory alignment. These checks establish software and file
behavior only. No biological dataset or scientific result was validated.

</details>

## License and Citation

The wrapper uses the [Apache-2.0 license](LICENSE). See the
[Snippy project](https://github.com/tseemann/snippy) and
`taf-snippy-v5.1.0-r1 snippy --citation` for credit. The original Snippy program,
its source and GPL v2 license are under `/opt/snippy`. The independent
[Core-SNP-filter 0.2.1](https://github.com/rrwick/Core-SNP-filter/tree/8ce782e2a50bd1e02c854f4894643b7ce0dbc812)
executable retains its GPL v3 or later terms. Its source, Cargo manifest,
dependency lock and license are in `/opt/snippy/share/core-snp-filter`.

Other components retain their own terms. Under `/opt/snippy/share`, see
`doc/conda.sha256` for exact binary URLs and checksums,
`doc/conda-packages.txt` and `doc/debian-packages.txt` for versions, and
`licenses/<package-build>/` for package metadata, recipes with source
locations and available license files. The GPL v3 text also covers
[samclip 0.4.0](https://github.com/tseemann/samclip/tree/v0.4.0).
For Debian components, consult `/usr/share/doc/<package>/copyright` and the
matching source version at [Debian Sources](https://sources.debian.org/)
or [Debian Snapshot](https://snapshot.debian.org/). Keep these notices,
corresponding source and source access available when redistributing.

### snpEff source and build materials

The Bioconda package `snpeff 4.3.1t hdfd78af_5` supplies the unmodified
snpEff **4.3t** JAR. Its [fixed source tree](https://github.com/pcingola/SnpEff/tree/1e988add3819717fdf753e106f0689285c1c630f)
includes the Java source, resources, libraries, [Maven manifest](https://github.com/pcingola/SnpEff/blob/1e988add3819717fdf753e106f0689285c1c630f/pom.xml)
and [build script](https://github.com/pcingola/SnpEff/blob/1e988add3819717fdf753e106f0689285c1c630f/scripts_build/make.sh).
The recipe's core ZIP supplies binaries. For editable source, use the
fixed tree or the Git instructions in [snpEff.SOURCE.txt](docker/notices/snpEff.SOURCE.txt).
The image keeps these instructions beside the JAR in
`/opt/conda/share/snpeff-4.3.1t-5/`. See `/usr/share/common-licenses/LGPL-3`
and `/usr/share/common-licenses/GPL-3` for the LGPL v3 terms and the
incorporated GPL v3 terms. If you offer the binary online, keep the source
directions with it and maintain equivalent access at no extra charge.

### Additional notices

The following notices accompany the [bedtools 2.31.1](https://github.com/arq5x/bedtools2/blob/v2.31.1/LICENSE)
and [vt 0.57721](https://github.com/atks/vt/blob/0.57721/LICENSE) executables.
The image also includes the complete notices as `bedtools-2.31.1.LICENSE`
and `vt-0.57721.LICENSE` in `/opt/snippy/share/licenses/`.

<details>
<summary>Full bedtools and vt license notices</summary>

bedtools 2.31.1

```text
The MIT License

Copyright (c) 2009-2019     Aaron Quinlan

Permission is hereby granted, free of charge, to any person obtaining
a copy of this software and associated documentation files (the
"Software"), to deal in the Software without restriction, including
without limitation the rights to use, copy, modify, merge, publish,
distribute, sublicense, and/or sell copies of the Software, and to
permit persons to whom the Software is furnished to do so, subject to
the following conditions:

The above copyright notice and this permission notice shall be
included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS
BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN
ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE
```


vt 0.57721

```text
The MIT License (MIT)

Copyright (c) 2013 Adrian Tan <atks@umich.edu>

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of
the Software, and to permit persons to whom the Software is furnished to do so,
subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS
FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
```

</details>

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
