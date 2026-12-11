FROM ubuntu:24.04

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get upgrade -y \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y \
        build-essential ca-certificates git iputils-ping libboost-all-dev \
        libpcap-dev libsqlite3-dev libssl-dev libsystemd-dev pkg-config \
        psmisc python3-venv software-properties-common sudo vim \
    && rm -rf /var/lib/apt/lists/*

ENV VIRTUAL_ENV=/opt/ndn-venv
ENV PATH="/opt/ndn-venv/bin:${PATH}"
RUN python3 -m venv "$VIRTUAL_ENV"
RUN git clone https://github.com/named-data/python-ndn.git /python-ndn \
    && git -C /python-ndn checkout --detach 150eb16681e324f0e17110eb6fb276d034a5916f \
    && pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir /python-ndn \
    && pip check

# Retain each source tree, including /NFD, for downstream research builds.
ARG BUILD_JOBS=2
RUN set -eu; \
    build_project() { \
        project="$1"; revision="$2"; \
        git clone "https://github.com/named-data/$project.git" "/$project"; \
        cd "/$project"; \
        git checkout --detach "$revision"; \
        git submodule update --init --recursive; \
        ./waf configure --libdir=/usr/local/lib; \
        ./waf build -j"$BUILD_JOBS"; \
        ./waf install -j"$BUILD_JOBS"; \
        ldconfig; \
    }; \
    build_project ndn-cxx 1d07fe6a79679c85e175554bd05639d7e8f7c8b8; \
    build_project NFD 23c535357d7902e727615523bcd28c1da7590db6; \
    build_project PSync cfe73af7a6b3ed64ae58cdda4337e50fedc62208; \
    build_project ndn-tools 65e2bfa4ecae6062da3a55e9514e679ea34418eb; \
    build_project NLSR bb59d40e3a71f1433beccae4eafdddd016f4ae91; \
    build_project ndn-svs f03c991568be6e0d373b61b5f83c7521e6a13476; \
    build_project ndn-traffic-generator f6cd5f8b060a081253ba4781e0b37e334d3a2faf

RUN cp /usr/local/etc/ndn/nfd.conf.sample /usr/local/etc/ndn/nfd.conf \
    && mkdir -p /var/lib/nlsr \
    && cd /ndn-svs \
    && ./waf configure --libdir=/usr/local/lib --enable-static --disable-shared --with-examples \
    && ./waf build -j"$BUILD_JOBS"
