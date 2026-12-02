# Open5GS 5G core, built from a pinned upstream tag.
# One image, many network functions: the service's `command` picks the binary.
FROM ubuntu:24.04

ARG OPEN5GS_VERSION=v2.7.7
ENV DEBIAN_FRONTEND=noninteractive

# Upstream build list + libidn-dev (missing from the upstream docs list,
# required by the freeDiameter subproject on Ubuntu 24.04) + runtime tools.
RUN apt-get update && apt-get install -y --no-install-recommends \
      python3-pip python3-setuptools python3-wheel ninja-build build-essential \
      flex bison git cmake meson pkg-config ca-certificates \
      libsctp-dev libgnutls28-dev libgcrypt-dev libssl-dev libidn-dev \
      libmongoc-dev libbson-dev libyaml-dev libnghttp2-dev libmicrohttpd-dev \
      libcurl4-gnutls-dev libtins-dev libtalloc-dev \
      iproute2 iptables iputils-ping curl tcpdump openssl xxd \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 --branch ${OPEN5GS_VERSION} \
      https://github.com/open5gs/open5gs.git /src/open5gs \
    && cd /src/open5gs \
    && meson setup build --prefix=/opt/open5gs \
    && ninja -C build \
    && ninja -C build install \
    && rm -rf /src/open5gs/build

ENV PATH="/opt/open5gs/bin:${PATH}" \
    LD_LIBRARY_PATH="/opt/open5gs/lib/x86_64-linux-gnu:/opt/open5gs/lib/aarch64-linux-gnu"

RUN mkdir -p /var/log/open5gs /etc/open5gs/hnet
COPY upf-entrypoint.sh /usr/local/bin/upf-entrypoint.sh
RUN chmod +x /usr/local/bin/upf-entrypoint.sh

WORKDIR /opt/open5gs
