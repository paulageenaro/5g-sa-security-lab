# 03 · SUPI vs SUCI concealment

**Question:** does the permanent subscriber identity (SUPI/IMSI) cross the air/N2 in clear text?

## Background

In 5G the UE sends a **SUCI**: the SUPI encrypted with the home network public key (ECIES, TS 33.501 Annex C). With the **null scheme** (protection scheme 0) the "concealed" part is just the MSIN in clear. Profile A uses X25519, Profile B secp256r1. Only the UDM (SIDF) holds the private key.

Lab profiles:
- `ue` → `protectionScheme: 0` (null scheme)
- `ue-suci` → `protectionScheme: 1` (Profile A), public key injected by `scripts/gen-hnet-keys.sh`

## Run

```bash
make capture NAME=03-suci
docker compose restart ue          # null scheme
make suci                          # Profile A
sleep 10 && docker compose logs udm | tail -20
```

Filter `nas-5gs.mm.message_type == 0x41` (Registration Request) and expand *5GS mobile identity*.

## Record

| | ue (scheme 0) | ue-suci (Profile A) |
|---|---|---|
| Protection scheme ID on the wire | – | – |
| MSIN visible? | – | – |
| Ephemeral public key present? | – | – |
| UDM de-concealed it? (log) | – | – |

## Going further

- Note that **Open5GS ships sample home-network private keys in its public repository** (`configs/open5gs/hnet/`). Discuss the risk of a deployment that never replaces them — anyone could de-conceal its SUCIs. This lab generates fresh keys instead.
- Try Profile B (`protectionScheme: 2`, `homeNetworkPublicKeyId: 2`, key printed by the script).
- Second registration: does the UE use SUCI again or a 5G-GUTI? Why does that matter for tracking?
