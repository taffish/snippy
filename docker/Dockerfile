FROM mambaorg/micromamba:1.5.10-bookworm-slim

ARG SNIPPY_VERSION=4.6.0

USER root
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV DEBIAN_FRONTEND=noninteractive
ENV MAMBA_ROOT_PREFIX=/opt/conda
ENV PATH=/opt/conda/bin:${PATH}

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      bash \
      ca-certificates \
      coreutils \
      findutils \
      gawk \
      grep \
      gzip \
      less \
      procps \
      sed \
      tar \
      unzip \
      xz-utils; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    mkdir -p /opt/snippy/share/doc /opt/snippy/share/licenses /opt/snippy/share/testdata; \
    chown -R mambauser:mambauser /opt/snippy

USER mambauser

RUN set -eux; \
    micromamba install -y -n base \
      -c conda-forge \
      -c bioconda \
      "snippy=${SNIPPY_VERSION}"; \
    micromamba list > /opt/snippy/share/doc/conda-packages.txt; \
    if [ -f /opt/conda/share/licenses/snippy/LICENSE ]; then \
      cp /opt/conda/share/licenses/snippy/LICENSE /opt/snippy/share/licenses/snippy.LICENSE; \
    elif ls /opt/conda/pkgs/snippy-${SNIPPY_VERSION}-*/info/licenses/LICENSE >/dev/null 2>&1; then \
      cp /opt/conda/pkgs/snippy-${SNIPPY_VERSION}-*/info/licenses/LICENSE /opt/snippy/share/licenses/snippy.LICENSE; \
    fi; \
    printf 'Snippy %s packaged for TAFFISH from bioconda with conda-forge/bioconda runtime dependencies.\n' "${SNIPPY_VERSION}" \
      > /opt/snippy/share/doc/README.taffish.txt; \
    micromamba clean -a -y; \
    rm -rf \
      /opt/conda/pkgs \
      /opt/conda/docs \
      /opt/conda/include \
      /opt/conda/*-conda-linux-gnu; \
    find /opt/conda -type f \( -name '*.a' -o -name '*.pyc' \) -delete; \
    find /opt/conda -type d -name '__pycache__' -prune -exec rm -rf '{}' +

USER root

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
    chmod 0755 /opt/snippy/share/testdata/snippy-smoke.sh

RUN set -eux; \
    snippy --version 2>&1 | grep -Fx "snippy ${SNIPPY_VERSION}" >/dev/null; \
    snippy --check 2>&1 | grep -F "Dependences look good" >/dev/null; \
    for exe in \
      snippy snippy-core snippy-multi snippy-clean_full_aln snippy-vcf_report snippy-vcf_to_tab \
      bwa samtools bcftools java snpEff samclip seqtk parallel freebayes freebayes-parallel \
      fasta_generate_regions.py vcfstreamsort vcfuniq vcffirstheader vt minimap2 bedtools snp-sites any2fasta; do \
      command -v "$exe" >/dev/null; \
    done; \
    /opt/snippy/share/testdata/snippy-smoke.sh all; \
    for exe in bwa samtools bcftools freebayes vt minimap2 bedtools snp-sites seqtk; do \
      ldd "$(command -v "$exe")" 2>/tmp/ldd.err | tee "/tmp/${exe}.ldd" >/dev/null || cat /tmp/ldd.err; \
      if grep -F "not found" "/tmp/${exe}.ldd" /tmp/ldd.err; then exit 1; fi; \
    done; \
    rm -rf /tmp/taf-snippy-* /tmp/*.ldd /tmp/ldd.err /root/.cache /home/mambauser/.cache; \
    find /opt/conda -type f -name '*.pyc' -delete; \
    find /opt/conda -type d -name '__pycache__' -prune -exec rm -rf '{}' +

WORKDIR /data

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=snippy
