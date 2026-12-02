# 5G SA Security Lab

A reproducible, container-based **5G Standalone** network (Open5GS core + UERANSIM gNB/UE) used to **capture, analyse and attack** 5G signalling in a controlled environment — with an extension that emulates **satellite (NTN) latency**.

> Built as a hands-on study of TS 33.501 security mechanisms: what they protect, what the defaults leave open, and how to verify it with packet captures.

![status](https://img.shields.io/badge/status-in%20progress-yellow) ![open5gs](https://img.shields.io/badge/Open5GS-v2.7.7-blue) ![ueransim](https://img.shields.io/badge/UERANSIM-v3.2.7-blue)

---

## Architecture

```mermaid
flowchart LR
  subgraph RAN["RAN (UERANSIM)"]
    UE["UE<br/>10.33.33.40"] -- "simulated radio<br/>UDP/4997" --- GNB["gNB<br/>10.33.33.30"]
  end
  subgraph CORE["5G Core (Open5GS v2.7.7)"]
    AMF["AMF .20"]
    SMF["SMF .18"]
    UPF["UPF .19"]
    SCP["SCP .11"]
    NRF["NRF .10"]
    AUSF["AUSF .12"]
    UDM["UDM .13"]
    UDR["UDR .14"]
    PCF["PCF .15"]
    NSSF["NSSF .16"]
    BSF["BSF .17"]
    DB[("MongoDB .2")]
  end
  GNB -- "N2 · NGAP/SCTP 38412" --> AMF
  GNB -- "N3 · GTP-U 2152" --> UPF
  SMF -- "N4 · PFCP 8805" --> UPF
  AMF & SMF & AUSF & UDM & UDR & PCF & NSSF & BSF -- "SBI · HTTP/2 7777" --> SCP
  SCP --> NRF
  UDR & PCF --> DB
  UPF -- "N6 · NAT" --> NET(("Internet"))
```

Every interface crosses one Linux bridge (`br-5glab`), so **a single capture shows N1/N2, N3, N4 and the SBI side by side**.

## Security scenarios

| # | Scenario | Question it answers | Guide |
|---|----------|---------------------|-------|
| 01 | Registration walkthrough | What does a full 5G registration + PDU session look like on the wire? | [docs/01](docs/01-registration-walkthrough.md) |
| 02 | Null ciphering (NEA0) | What leaks when NAS is not ciphered — and is that the default? | [docs/02](docs/02-null-ciphering.md) |
| 03 | SUPI vs SUCI | Does the permanent identity travel in clear? What does ECIES Profile A change? | [docs/03](docs/03-suci-concealment.md) |
| 04 | Rogue & cloned UEs | How does the core reject an unknown UE, or a UE with the wrong key? | [docs/04](docs/04-rogue-ue.md) |
| 05 | SBI exposure | What can an attacker inside the core do against an SBI with no TLS/OAuth2? | [docs/05](docs/05-sbi-exposure.md) |
| 06 | NTN latency | How do LEO/GEO round-trip times affect registration and session setup? | [docs/06](docs/06-ntn-latency.md) |

## Key findings

> Fill this section with **your own** measured results and link the relevant `.pcap` / screenshots.

- **F-01 (Scenario 02):** _…_
- **F-02 (Scenario 03):** _…_
- **F-03 (Scenario 05):** _…_
- **F-04 (Scenario 06):** _…_

## Quick start

Requirements: **Linux** host or VM (Ubuntu 22.04/24.04 recommended), Docker Engine + Compose v2, ~4 GB RAM, ~6 GB disk. The host kernel must support **SCTP** (needed by N2). WSL2 and Docker Desktop are *not* recommended — see [docs/00-setup.md](docs/00-setup.md).

```bash
git clone https://github.com/paulageenaro/5g-sa-security-lab.git
cd 5g-sa-security-lab
make setup        # loads sctp module, generates SUCI home-network keys
make build        # builds Open5GS + UERANSIM images from pinned tags (~10-15 min, once)
make up           # starts core + gNB
make provision    # inserts test subscribers in the UDR
make ue           # attaches the baseline UE
make status       # registration state + ping through the 5G user plane
```

Capture everything while you run a scenario:

```bash
make capture NAME=02-nea0     # Ctrl+C to stop -> captures/02-nea0-<timestamp>.pcap
```

## Repository layout

```
config/open5gs/     core network function configs (static IP plan 10.33.33.0/24)
config/ueransim/    gNB + UE profiles (baseline, SUCI, rogue, cloned, NTN)
docker/             Dockerfiles pinned to upstream release tags
scripts/            key generation, provisioning, SBI recon, NTN delay, status
docs/               setup, one guide per scenario, Wireshark cheat-sheet, findings template
captures/           your .pcap files (git-ignored except curated samples)
```

## Scope & ethics

Everything runs on an isolated Docker network against software I deploy myself. No real radio is transmitted and no third-party network is touched. The "attacks" are configuration and protocol experiments intended to understand and harden 5G deployments.

## References

- 3GPP TS 33.501 — Security architecture and procedures for 5G System
- 3GPP TS 23.501 — System architecture for the 5G System
- 3GPP TS 24.501 — NAS protocol for 5GS · TS 38.413 — NGAP
- 3GPP TS 29.510 — NRF services · TS 29.244 — PFCP · TS 29.281 — GTP-U
- 3GPP TR 38.821 — Solutions for NR to support Non-Terrestrial Networks
- [Open5GS](https://github.com/open5gs/open5gs) · [UERANSIM](https://github.com/aligungr/UERANSIM)

## Roadmap

- [ ] Enable TLS on the SBI and repeat Scenario 05
- [ ] Hardened profile: NEA2/NIA2 only, Profile B SUCI
- [ ] Automated detection rules (e.g. Zeek/Suricata) for the attacks above
- [ ] Replace UERANSIM with an NTN-aware stack (e.g. OpenAirInterface) for PHY/MAC-level NTN tests

---

**Author:** _Your Name_ — Telecommunications Engineering (MSc in progress) · interested in 5G/NTN security, satcom and cyber defence · [LinkedIn](https://linkedin.com/in/your-profile)
