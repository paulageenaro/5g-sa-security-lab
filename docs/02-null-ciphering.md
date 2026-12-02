# 02 · Null ciphering (NEA0)

**Question:** if NAS ciphering is "null", what can a passive observer of N1/N2 read? Is that the default?

## Background

TS 33.501 defines NEA0 (null ciphering) and NIA0 (null integrity). NIA0 is only meant for unauthenticated emergency sessions; NEA0 is allowed but means **no confidentiality**. The AMF picks the algorithm from its **ordered** preference list and the UE capabilities.

**Observation in this lab:** `config/open5gs/amf.yaml` reproduces the Open5GS upstream sample config, where `ciphering_order` is `[ NEA0, NEA1, NEA2 ]` — NEA0 is **first**. Verify what that implies.

## Run A — baseline (as shipped)

```bash
make capture NAME=02-nea0
docker compose restart ue
```

In Wireshark: *Edit → Preferences → Protocols → NAS-5GS →* enable **"Try to detect and decode 5G-EA0 ciphered messages"**.
Inspect **Security Mode Command** (selected algorithms) and then **Registration Accept** and **PDU Session Establishment Accept**. Can you read the 5G-GUTI, the allowed NSSAI, the UE IP address, DNS servers?

## Run B — hardened

Edit `config/open5gs/amf.yaml`:

```yaml
    integrity_order: [ NIA2, NIA1 ]
    ciphering_order: [ NEA2, NEA1 ]
```

```bash
docker compose restart amf gnb && sleep 3
make capture NAME=02-nea2
docker compose restart ue
```

Repeat the inspection. Which messages are now opaque? Which are still readable, and why (hint: messages sent **before** Security Mode Command)?

## Record

| | Run A (NEA0) | Run B (NEA2) |
|---|---|---|
| Selected NEA / NIA | – | – |
| 5G-GUTI readable? | – | – |
| UE IP readable in PDU Session Accept? | – | – |
| Messages readable before SMC | – | – |

**Open question:** "Secure-by-default?" — what an operator must change, and how to detect NEA0 selection from N2 monitoring.
