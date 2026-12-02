# 05 · SBI exposure (no TLS, no OAuth2)

**Question:** an attacker gains a foothold on the core network segment (compromised container, misconfigured VLAN). What can they do against the Service-Based Interface?

## Background

The 5G core NFs talk HTTP/2 + JSON (SBI). TS 33.501 specifies **TLS** to protect the SBI and **OAuth 2.0** service authorization with the NRF as authorization server. Lab default: plain-text HTTP/2 (h2c), no client authentication — common in labs and test beds.

## Run

```bash
make capture NAME=05-sbi
docker compose --profile attacks run --rm attacker /scripts/sbi-recon.sh
docker compose --profile attacks run --rm -e REGISTER_FAKE_NF=1 attacker /scripts/sbi-recon.sh
```

The script:
1. Lists every registered NF (`nnrf-nfm`) — full topology map.
2. Discovers the UDM pretending to be an AMF (`nnrf-disc`).
3. *(optional)* **Registers a fake UDM** at the attacker IP.
4. Re-runs discovery: is the fake UDM now offered to legitimate consumers?

> Pre-validated by the author: with this config the NRF answered `HTTP 201` to the fake registration and returned the attacker IP in UDM discovery results. Evidence from the reference run is pending.

## Record

| Check | Result | Evidence (frame # / output) |
|-------|--------|-----------------------------|
| NF inventory obtainable without credentials | – | – |
| Profiles leak IPs, PLMN, allowed NF types | – | – |
| Fake NF registration accepted (HTTP code) | – | – |
| Fake NF returned by discovery | – | – |
| Does the fake NF survive heartbeat expiry? | – | – |

Clean up: the script prints a `DELETE` command for the fake instance.

## Hardening experiment (roadmap)

Enable TLS on the SBI (Open5GS ships TLS options in its sample configs; see upstream `configs/open5gs/*.yaml` and `configs/tls/`). Repeat steps 1–4 and compare. Map each finding to MITRE FiGHT (5G threat matrix) techniques.
