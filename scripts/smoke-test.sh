#!/usr/bin/env bash
# End-to-end smoke test of the lab. Run after `make up && make provision`:
#   ./scripts/smoke-test.sh          (or: make test)
# Checks: N2 setup, baseline UE registration + PDU session + user plane,
# SUCI Profile A UE, rogue UE rejected, cloned UE (wrong K) rejected,
# and SBI reachable without auth (Scenario 05 precondition).
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

WAIT=${WAIT:-90}
FAILED=0
pass() { echo "[PASS] $*"; }
fail() { echo "[FAIL] $*"; FAILED=1; }
warn() { echo "[WARN] $*"; }

logs() { docker compose --profile '*' logs --no-color "$1" 2>/dev/null; }

# wait_log <service> <regex> -- poll the service logs until regex matches
wait_log() {
  local i
  for ((i = 0; i < WAIT; i++)); do
    logs "$1" | grep -qE "$2" && return 0
    sleep 1
  done
  return 1
}

echo "== 1. N2: gNB <-> AMF NG Setup =="
if wait_log gnb 'NG Setup procedure is successful'; then pass "NG Setup"; else fail "NG Setup"; fi

echo "== 2. Baseline UE: registration + PDU session =="
docker compose up -d ue >/dev/null 2>&1
if wait_log ue 'Initial Registration is successful'; then pass "registration"; else fail "registration"; fi
if wait_log ue 'PDU Session establishment is successful'; then pass "PDU session"; else fail "PDU session"; fi

echo "== 3. User plane: UE -> GTP-U -> UPF =="
if docker compose exec -T ue ping -c 3 -W 2 -I uesimtun0 10.45.0.1 >/dev/null 2>&1; then
  pass "ping UPF gateway 10.45.0.1 via uesimtun0"
else
  fail "ping UPF gateway via uesimtun0"
fi
if docker compose exec -T ue curl -s -m 10 -o /dev/null --interface uesimtun0 http://example.com; then
  pass "Internet (HTTP) via N6 NAT"
else
  warn "no Internet through N6 (host egress may block it; not fatal)"
fi

echo "== 4. SUCI Profile A UE (Scenario 03) =="
docker compose --profile suci up -d ue-suci >/dev/null 2>&1
if wait_log ue-suci 'Initial Registration is successful'; then pass "SUCI UE registered (UDM de-concealed SUCI)"; else fail "SUCI UE registration"; fi

echo "== 5. Rogue + cloned UEs must NOT register (Scenario 04) =="
docker compose --profile attacks up -d ue-rogue ue-wrongkey >/dev/null 2>&1
sleep 20
for s in ue-rogue ue-wrongkey; do
  if logs "$s" | grep -q 'Registration is successful'; then
    fail "$s registered (should have been rejected)"
  else
    reason=$(logs "$s" | grep -iE 'reject|fail|mismatch' | head -1 | sed -E 's/^[^]]*\] *//')
    pass "$s not registered${reason:+ -- $reason}"
  fi
done

echo "== 6. SBI without TLS/OAuth2 (Scenario 05) =="
out=$(docker compose --profile attacks run --rm -T attacker /scripts/sbi-recon.sh 2>&1)
if grep -q 'nfInstances' <<<"$out"; then pass "NRF discovery answered an unauthenticated request"; else fail "SBI recon"; echo "$out" | head -20; fi

echo
if ((FAILED)); then echo "SMOKE TEST: FAILED"; exit 1; fi
echo "SMOKE TEST: OK"
