FROM docker.io/mambaorg/micromamba:1.5.10-bookworm-slim@sha256:e3797091302382ea841498bc93a7b0a50f7c1448333d5e946d2d1608d0c5f43d

USER root
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV DEBIAN_FRONTEND=noninteractive
ENV MAMBA_ROOT_PREFIX=/opt/conda
ENV PATH=/opt/snippy/bin:/opt/conda/bin:${PATH}

# Keep the signed bookworm package updates. Rebuild from the same base on
# repository changes and compare the package manifest before accepting it.
RUN set -eux; \
    apt-get -o Acquire::Retries=4 update; \
    apt-get -o Acquire::Retries=4 install -y --no-install-recommends \
      bash ca-certificates coreutils curl debianutils diffutils findutils \
      gawk grep gzip less openjdk-17-jre-headless procps sed tar unzip xz-utils zlib1g; \
    rm -rf /var/lib/apt/lists/*; \
    install -d -m 0755 /opt/snippy/{bin,etc,perl5/Snippy,share/{doc,licenses,testdata}}; \
    chown mambauser:mambauser /opt/snippy/share/{doc,licenses}; \
    dpkg-query -W > /opt/snippy/share/doc/debian-packages.txt

# Debian's headless JRE supplies the Java executable used by snpEff.
# Its conda JRE would conflict with the required compression libraries.
# Per-platform hashes from the public conda-forge and Bioconda repositories.
# micromamba 1.5 treats URL fragments as MD5. Validate every archive with
# SHA-256 before an offline explicit install. Retry the same URLs on transient
# errors. A changed archive requires a new audited lock and fresh tests.
ARG TARGETARCH
COPY docker/conda-${TARGETARCH}.sha256 /opt/snippy/share/doc/conda.sha256
USER mambauser
RUN set -eux; \
    work="$(mktemp -d)"; cd "$work"; \
    printf '@EXPLICIT\n' > packages.txt; \
    while read -r hash url; do \
      file="${url#https://conda.anaconda.org/}"; mkdir -p "${file%/*}"; \
      printf 'file://%s/%s\n' "$work" "$file" >> packages.txt; \
    done < /opt/snippy/share/doc/conda.sha256; \
    xargs -P 4 -n 2 bash -euc ' \
      file="${2#https://conda.anaconda.org/}"; \
      curl -fsSL --proto "=https" --retry 4 --connect-timeout 30 --max-time 600 "$2" -o "$file"; \
      printf "%s  %s\n" "$1" "$file" | sha256sum -c -' _ \
      < /opt/snippy/share/doc/conda.sha256; \
    micromamba install --offline --no-rc -y -n base -f packages.txt; \
    micromamba list -n base > /opt/snippy/share/doc/conda-packages.txt; \
    for info in /opt/conda/pkgs/*/info; do \
      pkg="${info%/info}"; dst="/opt/snippy/share/licenses/${pkg##*/}"; \
      mkdir -p "$dst"; \
      for item in about.json index.json licenses recipe; do \
        if [ -e "$info/$item" ]; then cp -R "$info/$item" "$dst/"; fi; \
      done; \
    done; \
    cd /; rm -rf "$work" /opt/conda/pkgs /opt/conda/docs /opt/conda/include \
      /opt/conda/*-conda-linux-gnu; \
    find /opt/conda -type f \( -name '*.a' -o -name '*.pyc' \) -delete; \
    find /opt/conda -type d -name '__pycache__' -prune -exec rm -rf '{}' +

USER root
# v5.0.0 was not in Bioconda when this package was built. Install the original
# scripts with their relative layout. Include the corresponding source for
# Core-SNP-filter v0.2.1. Exclude upstream datasets, demos and benchmarks.
# Never substitute a moving branch or skip a digest on a failed download.
COPY docker/upstream.sha256 docker/core-snp-filter.sha256 /opt/snippy/share/doc/
RUN set -eux; \
    fetch_files() { \
      local repo="$1" manifest="$2" hash file; \
      while read -r hash file; do \
        curl -fsSL --proto '=https' --retry 4 --connect-timeout 30 --max-time 120 \
          "https://raw.githubusercontent.com/$repo/$file" -o "$file"; \
      done < "$manifest"; \
      sha256sum -c "$manifest"; \
    }; \
    cd /opt/snippy; \
    fetch_files tseemann/snippy/efa7b127d1f287562bde4bb50b4d50c28f3147cf share/doc/upstream.sha256; \
    chmod 0755 bin/*; cp LICENSE share/licenses/snippy.LICENSE; \
    mkdir -p share/core-snp-filter/src; cd share/core-snp-filter; \
    fetch_files rrwick/Core-SNP-filter/8ce782e2a50bd1e02c854f4894643b7ce0dbc812 ../doc/core-snp-filter.sha256

RUN set -eux; \
    perl -e ' \
      use strict; use warnings; \
      sub wrap { my ($id,$s)=@_; print ">$id\n"; $s =~ s/(.{1,80})/$1\n/g; print $s; } \
      my @b=qw(A C G T); my $state=246813579; my $ref=""; \
      for (1..3600) { $state = (1103515245*$state + 12345) % 2147483648; $ref .= $b[($state >> 16) % 4]; } \
      my $ctg1=$ref; substr($ctg1, 1199, 1) = substr($ref,1199,1) eq "A" ? "G" : "A"; \
      my $ctg2=$ref; substr($ctg2, 1799, 1) = substr($ref,1799,1) eq "C" ? "T" : "C"; \
      open my $rf, ">", "/opt/snippy/share/testdata/ref.fa" or die $!; select $rf; wrap("ref", $ref); close $rf; \
      open my $c1, ">", "/opt/snippy/share/testdata/ctgs1.fa" or die $!; select $c1; wrap("sample1", $ctg1); close $c1; \
      open my $c2, ">", "/opt/snippy/share/testdata/ctgs2.fa" or die $!; select $c2; wrap("sample2", $ctg2); close $c2; \
    '

COPY docker/snippy-smoke.sh /opt/snippy/share/testdata/snippy-smoke.sh
RUN set -eux; \
    chmod 0755 /opt/snippy/share/testdata/snippy-smoke.sh; \
    for exe in \
      snippy snippy-core snippy-multi snippy-clean_full_aln snippy-fasta_to_bed \
      snippy-vcf_extract_subs snippy-vcf_report snippy-vcf_to_tab \
      bwa samtools bcftools java snpEff samclip seqtk parallel freebayes freebayes-parallel \
      fasta_generate_regions.py vcfstreamsort vcfuniq vcffirstheader vt minimap2 bedtools \
      snp-sites any2fasta coresnpfilter perl gzip which; do \
      command -v "$exe"; \
    done; \
    /opt/snippy/share/testdata/snippy-smoke.sh helpers; \
    for exe in bwa samtools bcftools freebayes vt minimap2 bedtools snp-sites seqtk coresnpfilter; do \
      ldd "$(command -v "$exe")" 2>&1 | tee /tmp/snippy.ldd; \
      if grep -F "not found" /tmp/snippy.ldd; then exit 1; fi; \
    done; \
    rm -f /tmp/snippy.ldd; \
    rm -rf /root/.cache /home/mambauser/.cache

# Keep the upstream notices and the source directions with standalone images.
# Recheck these versioned files and the JAR location when changing the locks.
COPY docker/notices/bedtools-2.31.1.LICENSE docker/notices/vt-0.57721.LICENSE /opt/snippy/share/licenses/
COPY docker/notices/snpEff.SOURCE.txt /opt/conda/share/snpeff-4.3.1t-5/

WORKDIR /data
ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=snippy
