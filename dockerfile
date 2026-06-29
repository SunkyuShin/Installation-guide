FROM ubuntu:22.04

SHELL ["/bin/bash", "-lc"]
ENV DEBIAN_FRONTEND=noninteractive

# --------------------------------------------------------------------
# System packages
# --------------------------------------------------------------------
RUN apt-get update && apt-get install -y \
    make \
    gcc \
    g++ \
    gfortran \
    git \
    wget \
    curl \
    graphviz \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# --------------------------------------------------------------------
# Miniconda (Python 3.9)
# --------------------------------------------------------------------
WORKDIR /root

RUN wget https://repo.anaconda.com/miniconda/Miniconda3-py39_25.1.1-2-Linux-x86_64.sh && \
    bash Miniconda3-py39_25.1.1-2-Linux-x86_64.sh -b -p /miniconda && \
    rm -f Miniconda3-py39_25.1.1-2-Linux-x86_64.sh

ENV PATH=/miniconda/bin:$PATH

# --------------------------------------------------------------------
# Source
# --------------------------------------------------------------------
WORKDIR /rmg

RUN git clone --single-branch --branch pdep_spin_39 --depth 1 \
    https://github.com/donerancl/RMG-Py.git

RUN git clone --single-branch --branch 2024_updates --depth 1 \
    https://github.com/yuchikao/RMG-database.git RMG-database

ENV RMG_DATABASE=/rmg/RMG-database

WORKDIR /rmg/RMG-Py

# --------------------------------------------------------------------
# Conda
# --------------------------------------------------------------------
ENV ANACONDA_PKGS_TOS=accept

RUN conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main && \
    conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r


RUN conda env create -f environment.yml



# 캐시 삭제
RUN conda clean -afy

# --------------------------------------------------------------------
# Default
# --------------------------------------------------------------------
CMD ["/bin/bash"]