FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    wget curl git build-essential cmake zlib1g-dev libbz2-dev \
    liblzma-dev libcurl4-openssl-dev libssl-dev \
    openjdk-11-jdk python3 python3-pip \
    r-base r-base-dev libxml2-dev \
    tabix && \
    apt-get clean
RUN ln -s /usr/bin/python3 /usr/bin/python

# BWA
RUN git clone https://github.com/lh3/bwa.git && \
    cd bwa && make -j4 && \
    cp bwa /usr/local/bin/ && cd .. && rm -rf bwa

# htslib + samtools
RUN wget -q https://github.com/samtools/htslib/releases/download/1.19/htslib-1.19.tar.bz2 && \
    tar xjf htslib-1.19.tar.bz2 && cd htslib-1.19 && \
    ./configure --prefix=/usr/local && make -j4 && make install && \
    cd .. && rm -rf htslib-1.19*

RUN wget -q https://github.com/samtools/samtools/releases/download/1.19/samtools-1.19.tar.bz2 && \
    tar xjf samtools-1.19.tar.bz2 && cd samtools-1.19 && \
    ./configure --prefix=/usr/local --with-htslib=/usr/local --without-curses && \
    make -j4 && make install && cd .. && rm -rf samtools-1.19*

# GATK
RUN wget -q https://github.com/broadinstitute/gatk/releases/download/4.2.6.1/gatk-4.2.6.1.zip && \
    unzip -q gatk-4.2.6.1.zip && mv gatk-4.2.6.1 /opt/gatk && \
    ln -s /opt/gatk/gatk /usr/local/bin/gatk && \
    rm gatk-4.2.6.1.zip

# SvABA
RUN git clone --recursive https://github.com/walaj/svaba.git && \
    cd svaba && git checkout v1.2.0 && git submodule update --init --recursive && \
    cd SeqLib && ./configure CFLAGS="-fcommon" CXXFLAGS="-fcommon" && make -j4 CFLAGS="-fcommon" CXXFLAGS="-fcommon" && cd .. && \
    ./configure CFLAGS="-fcommon" CXXFLAGS="-fcommon" && make -j4 CFLAGS="-fcommon" CXXFLAGS="-fcommon" && \
    cp src/svaba/svaba /usr/local/bin/ && \
    cd .. && rm -rf svaba

# HMMcopy utils
RUN git clone https://github.com/shahcompbio/hmmcopy_utils.git && \
    cd hmmcopy_utils && cmake . && make -j4 && \
    cp bin/* /usr/local/bin/ && cd .. && rm -rf hmmcopy_utils

# HMMcopy R package
RUN R -e 'install.packages("BiocManager", repos="https://cloud.r-project.org"); BiocManager::install("HMMcopy", ask=FALSE)'

ENV LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH
