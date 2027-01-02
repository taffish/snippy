snippy 5.1.0-r1

Snippy calls haploid variants and combines runs against the same reference.

Usage:
  taf-snippy --help                 Installed wrapper help
  taf-snippy --version              Package version
  taf-snippy -- --help              Native snippy options
  taf-snippy snippy --version       Native program version
  taf-snippy snippy --check         Check runtime dependencies
  taf-snippy snippy-core --check    Check alignment dependencies

Use -- before options for the default snippy command. Name any helper first.
Use a new writable work folder. Keep local input copies outside a fresh --outdir.
Keep backups elsewhere. Use names without spaces in the mounted work folder and home.
No external database is needed. Snippy can build a per-run snpEff database
under reference/ from supported features in GenBank or EMBL input.

Protect existing files
  Avoid snippy --force. It can replace matching files and leave stale ones.
  If --reference points to reference/ref.fa in a reused --outdir, --force can
  empty that input and leave an empty reference/ref.gff before exit 2. Version
  5.1.0 stops if it cannot enter the directory. Check paths, permissions and logs.
  Give snippy-core a fresh --prefix away from inputs. Check folders first.
  It can replace PREFIX.ref.fa before failing on a missing or duplicate folder.
  If --ref points to PREFIX.ref.fa, snippy-core can empty the reference and exit 2.
  Use new paths for > and --outfile. Check input hashes, stderr and outputs
  even on exit 0. Restore lost files from backup and retry in a new folder.

Examples
  taf-snippy -- --cpus 1 --ram 1 --outdir one --ref ref.fa --ctgs ctgs1.fa
  taf-snippy snippy --cpus 1 --ram 1 --outdir two --ref ref.fa --ctgs ctgs2.fa --all-files
  taf-snippy snippy-core --ref ref.fa one two
  taf-snippy snippy-clean_full_aln core.full.aln > clean.aln
  taf-snippy snippy-multi samples.tsv --ref ref.fa --cpus 1 --ram 1 > preview.txt

Use FASTA, GenBank or EMBL for --ref. A GFF file with embedded FASTA fails.
Choose one input mode per run. Replace --ctgs FILE with --se FILE, paired
--R1 FILE --R2 FILE, --peil FILE for interleaved reads, or --bam FILE.
Values below 1 for --subsample conflict with --bam or --ctgs. Keep
--minfrac between 0 and 1. Check available memory and snps.log. The examples
use a smaller budget than the default --ram 8 for tiny files.
In v5, --mincov 0 and --minfrac 0 select automatic settings.

The default snps prefix gives .vcf, .tab, .bam, .bam.bai, .raw.vcf,
.aligned.fa and .log in each result folder. --all-files also retains
consensus files, compressed VCF, index, CSV, HTML and intermediate files.
--cleanup removes BAM, raw VCF and more, even with --all-files.
snippy-core needs distinct result folder names with .aligned.fa and .vcf.
Check core.full.aln, core.aln and core.txt. --fuzzy defaults to 0.95.
Legacy --noref is ignored and --aformat leaves FASTA output unchanged.
snippy-multi reads tab-separated ID and one or two file paths per row.
It prints shell commands with absolute input paths. Review before use.
The last line uses reference/ref.fa from the first ID in sorted order.
snippy-clean_full_aln needs a file or - for stdin. Without arguments it prints usage.

Other helpers
  taf-snippy snippy-fasta_to_bed input.aln > mask.txt
  taf-snippy snippy-vcf_extract_subs one/snps.vcf > subs.vcf
  taf-snippy snippy-vcf_to_tab --vcf one/snps.vcf --ref one/reference/ref.fa > calls.tsv
  taf-snippy snippy-vcf_report --vcf one/snps.vcf --ref one/reference/ref.fa --bam one/snps.bam --html --cpus 1 > report.html

snippy-vcf_report rejects a positional VCF. Supply the indexed BAM and
reference. It prints text unless --html is set. Inside a default result
folder, --auto selects standard names for vcf_report and vcf_to_tab.
For records to display, snippy-vcf_report can create a missing .fai beside
the FASTA. If that directory is unwritable, it can report an error yet
exit 0 with an incorrect report of the usual length. A mismatched .fai
can do this silently, even if only the FASTA line wrapping changed.
A missing or corrupt BAM index can leave partial output before exit 1.
Use copies with readable indexes matched to the exact files. Discard
suspect output, restore or rebuild the matching indexes and rerun to a
fresh file. Check stderr and the full report against the original inputs.
snippy-vcf_extract_subs --ref prints usage and exits 0. Omit --ref.
A missing input can give exit 0 and empty or header-only output from
snippy-clean_full_aln or any of the three VCF helpers. Check readability,
headers and expected records. snippy-fasta_to_bed opens --outfile first.
A missing input can truncate it. Omitting all inputs can give exit 0.
If --outfile points to an input, the tool can empty that input and exit 0.
Some helper --help requests print usage and exit 1.

Backends
  TAFFISH_CONTAINER_BACKEND=docker taf-snippy snippy --check
  TAFFISH_CONTAINER_BACKEND=podman taf-snippy snippy --check
  TAFFISH_CONTAINER_BACKEND=apptainer taf-snippy snippy --check

Docker and Podman use native linux/amd64 or linux/arm64. Apptainer was
checked on Linux amd64. Verify output ownership inside and outside the tool.
On Linux use your UID and GID with Docker. Rootless Podman default mapping
worked here. Adding --userns keep-id alone can leave read-only host files.
