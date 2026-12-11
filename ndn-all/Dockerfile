FROM ubuntu:24.04

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
        build-essential ca-certificates git iputils-ping libboost-all-dev \
        libpcap-dev libsqlite3-dev libssl-dev libsystemd-dev pkg-config \
        psmisc python3-venv software-properties-common sudo vim \
    && rm -rf /var/lib/apt/lists/*

ENV VIRTUAL_ENV=/opt/ndn-venv
ENV PATH="/opt/ndn-venv/bin:${PATH}"
RUN python3 -m venv "$VIRTUAL_ENV"
RUN git clone https://github.com/named-data/python-ndn.git /python-ndn \
    && git -C /python-ndn checkout --detach 00727d842d6966f5bf24590334a5a62589da98e7 \
    && pip install --no-cache-dir /python-ndn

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
    build_project ndn-cxx 0751bba88021b745c1a0ab7198efd279756c9a3c; \
    build_project NFD a1480a7c947dc6a48ee12c6c0637fc488c0c73a1; \
    build_project PSync b65d6db9f6300a39e006c43f7a9a51d796a562a5; \
    build_project ndn-tools 435d201dc6d4a52c86808dae604f0b1b78fdb59c; \
    build_project NLSR e8c3f168f39071074dab6afdbed37559ef9849ec; \
    build_project ndn-svs e0c436e6e28426071c6d5f4407b3e2184c46ac46; \
    build_project ndn-traffic-generator f6cd5f8b060a081253ba4781e0b37e334d3a2faf

RUN cp /usr/local/etc/ndn/nfd.conf.sample /usr/local/etc/ndn/nfd.conf \
    && mkdir -p /var/lib/nlsr \
    && cd /ndn-svs \
    && ./waf configure --libdir=/usr/local/lib --enable-static --disable-shared --with-examples \
    && ./waf build -j"$BUILD_JOBS"
