#!/usr/bin/env bash
# Scenario 06 -- emulate satellite round-trip delay on the UE<->gNB radio link
# and measure how long registration + PDU session setup take.
#   ./scripts/ntn-delay.sh 0      # terrestrial baseline
#   ./scripts/ntn-delay.sh 26     # LEO 600 km, worst-case RTT (~26 ms)
#   ./scripts/ntn-delay.sh 541    # GEO transparent payload, worst-case RTT (~541 ms)
# Delay is added on the UE container egress (whole RTT in one direction:
# equivalent for request/response timing). Needs sch_netem on the host kernel.
set -euo pipefail
cd "$(dirname "$0")/.."
RTT_MS=${1:?usage: $0 <rtt_ms>}

OUT=$(docker compose run --rm --no-deps -T ue-ntn sh -c "
  if [ $RTT_MS -gt 0 ]; then tc qdisc add dev eth0 root netem delay ${RTT_MS}ms; fi
  timeout 60 nr-ue -c /etc/ueransim/ue-ntn.yaml" 2>&1 || true)

echo "$OUT" > "logs/ntn-${RTT_MS}ms.log"
# UERANSIM lines look like: [2026-12-01 10:00:00.123] [nas] [info] ...
ts() { grep -m1 -E "$1" <<<"$OUT" | sed -E 's/^\[[0-9-]+ ([0-9:.]+)\].*/\1/'; }
T0=$(ts '^\[[0-9-]+ [0-9:.]+\]')
T_REG=$(ts 'Registration is successful')
T_PDU=$(ts 'PDU Session establishment is successful')

if [[ -n ${T0} && -n ${T_REG} && -n ${T_PDU} ]]; then
  awk -v t0="$T0" -v r="$T_REG" -v p="$T_PDU" -v rtt="$RTT_MS" '
    function s(t, a) { split(t, a, ":"); return a[1]*3600 + a[2]*60 + a[3] }
    BEGIN { printf "RTT=%sms  registration=%.3fs  pdu_session=%.3fs\n",
            rtt, s(r) - s(t0), s(p) - s(t0) }' | tee -a logs/ntn-results.txt
else
  echo "[!] UE did not complete registration within 60 s -- see logs/ntn-${RTT_MS}ms.log"
fi
