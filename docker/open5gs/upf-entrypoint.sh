#!/bin/sh
# Prepares the UPF data plane (N6) before starting open5gs-upfd.
# Mirrors the "ogstun" + NAT steps from the Open5GS quickstart.
set -eu

UE_SUBNET="${UE_SUBNET:-10.45.0.0/16}"
UE_GW="${UE_GW:-10.45.0.1/16}"

if ! ip link show ogstun >/dev/null 2>&1; then
  ip tuntap add name ogstun mode tun
fi
ip addr replace "$UE_GW" dev ogstun
ip link set ogstun up

sysctl -w net.ipv4.ip_forward=1 >/dev/null
iptables -t nat -C POSTROUTING -s "$UE_SUBNET" ! -o ogstun -j MASQUERADE 2>/dev/null \
  || iptables -t nat -A POSTROUTING -s "$UE_SUBNET" ! -o ogstun -j MASQUERADE

exec open5gs-upfd -c /etc/open5gs/upf.yaml
