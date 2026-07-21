# syntax=docker/dockerfile:1.7

FROM ubuntu:22.04@sha256:0e0a0fc6d18feda9db1590da249ac93e8d5abfea8f4c3c0c849ce512b5ef8982

ARG DEBIAN_FRONTEND=noninteractive
ARG PYTHON_NDN_REF=40f2f7c414be5a9f9436d5388ce7316fb0ebf023
ARG NDN_CXX_REF=1add3f525c5ad4c84744d3d484e5c86dd7ade296
ARG NFD_REF=76784d7333a0219309681ba4bc04da59c955fcc9
ARG PSYNC_REF=4debf9967d25c34955fc7f082b8d0fb16c1de71d
ARG NDN_TOOLS_REF=f60c2907240db153b8795005ddf346e33500c664
ARG NLSR_REF=73a96d2cecbdd3e67ee0cb38c64bf2fb74afa45b
ARG NDN_SVS_REF=e0c436e6e28426071c6d5f4407b3e2184c46ac46
ARG NDN_TRAFFIC_GENERATOR_REF=f6cd5f8b060a081253ba4781e0b37e334d3a2faf

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    git \
    iputils-ping \
    libboost-all-dev \
    libpcap-dev \
    libsqlite3-dev \
    libssl-dev \
    libsystemd-dev \
    pkg-config \
    psmisc \
    python3 \
    python3-pip \
    software-properties-common \
    vim \
  && rm -rf /var/lib/apt/lists/*

ENV PKG_CONFIG_PATH=/usr/local/lib/pkgconfig

RUN python3 -m pip install --no-cache-dir \
  "git+https://github.com/named-data/python-ndn.git@${PYTHON_NDN_REF}"

RUN git init /tmp/ndn-cxx \
  && git -C /tmp/ndn-cxx remote add origin https://github.com/named-data/ndn-cxx.git \
  && git -C /tmp/ndn-cxx fetch --depth 1 origin "${NDN_CXX_REF}" \
  && git -C /tmp/ndn-cxx checkout --detach FETCH_HEAD \
  && cd /tmp/ndn-cxx \
  && ./waf configure \
  && ./waf \
  && ./waf install \
  && ldconfig \
  && rm -rf /tmp/ndn-cxx

RUN git init /tmp/NFD \
  && git -C /tmp/NFD remote add origin https://github.com/named-data/NFD.git \
  && git -C /tmp/NFD fetch --depth 1 origin "${NFD_REF}" \
  && git -C /tmp/NFD checkout --detach FETCH_HEAD \
  && git -C /tmp/NFD submodule update --init --recursive \
  && cd /tmp/NFD \
  && ./waf configure \
  && ./waf \
  && ./waf install \
  && cp /usr/local/etc/ndn/nfd.conf.sample /usr/local/etc/ndn/nfd.conf \
  && ldconfig \
  && rm -rf /tmp/NFD

RUN git init /tmp/PSync \
  && git -C /tmp/PSync remote add origin https://github.com/named-data/PSync.git \
  && git -C /tmp/PSync fetch --depth 1 origin "${PSYNC_REF}" \
  && git -C /tmp/PSync checkout --detach FETCH_HEAD \
  && cd /tmp/PSync \
  && ./waf configure \
  && ./waf \
  && ./waf install \
  && ldconfig \
  && rm -rf /tmp/PSync

RUN git init /tmp/ndn-tools \
  && git -C /tmp/ndn-tools remote add origin https://github.com/named-data/ndn-tools.git \
  && git -C /tmp/ndn-tools fetch --depth 1 origin "${NDN_TOOLS_REF}" \
  && git -C /tmp/ndn-tools checkout --detach FETCH_HEAD \
  && cd /tmp/ndn-tools \
  && ./waf configure \
  && ./waf \
  && ./waf install \
  && ldconfig \
  && rm -rf /tmp/ndn-tools

RUN git init /tmp/NLSR \
  && git -C /tmp/NLSR remote add origin https://github.com/named-data/NLSR.git \
  && git -C /tmp/NLSR fetch --depth 1 origin "${NLSR_REF}" \
  && git -C /tmp/NLSR checkout --detach FETCH_HEAD \
  && cd /tmp/NLSR \
  && ./waf configure \
  && ./waf \
  && ./waf install \
  && mkdir -p /var/lib/nlsr \
  && ldconfig \
  && rm -rf /tmp/NLSR

RUN git init /tmp/ndn-svs \
  && git -C /tmp/ndn-svs remote add origin https://github.com/named-data/ndn-svs.git \
  && git -C /tmp/ndn-svs fetch --depth 1 origin "${NDN_SVS_REF}" \
  && git -C /tmp/ndn-svs checkout --detach FETCH_HEAD \
  && cd /tmp/ndn-svs \
  && ./waf configure \
  && ./waf \
  && ./waf install \
  && ldconfig \
  && rm -rf /tmp/ndn-svs

RUN git init /tmp/ndn-traffic-generator \
  && git -C /tmp/ndn-traffic-generator remote add origin https://github.com/named-data/ndn-traffic-generator.git \
  && git -C /tmp/ndn-traffic-generator fetch --depth 1 origin "${NDN_TRAFFIC_GENERATOR_REF}" \
  && git -C /tmp/ndn-traffic-generator checkout --detach FETCH_HEAD \
  && cd /tmp/ndn-traffic-generator \
  && ./waf configure \
  && ./waf \
  && ./waf install \
  && ldconfig \
  && rm -rf /tmp/ndn-traffic-generator

CMD ["/bin/bash"]
