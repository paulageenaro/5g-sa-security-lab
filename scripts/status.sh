#!/usr/bin/env bash
# Quick health check of the lab.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
docker compose ps --format 'table {{.Service}}\t{{.State}}\t{{.Status}}'
echo
echo "== UE (baseline) =="
docker compose logs ue 2>/dev/null | grep -E 'Registration is successful|PDU Session establishment|TUN interface' | tail -3
echo
echo "== Data plane: ping 1.1.1.1 through the 5G core (uesimtun0) =="
docker compose exec -T ue ping -c 3 -I uesimtun0 1.1.1.1 || echo "[!] no data plane yet"
