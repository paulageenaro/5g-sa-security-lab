# UERANSIM gNB + UE simulator, built from a pinned upstream tag.
FROM ubuntu:24.04

ARG UERANSIM_VERSION=v3.2.7
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
      make gcc g++ cmake git ca-certificates libsctp-dev lksctp-tools \
      iproute2 iputils-ping curl tcpdump \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 --branch ${UERANSIM_VERSION} \
      https://github.com/aligungr/UERANSIM.git /opt/UERANSIM \
    && cd /opt/UERANSIM && make

ENV PATH="/opt/UERANSIM/build:${PATH}"
WORKDIR /opt/UERANSIM
