# 01 · Registration walkthrough (baseline)

**Goal:** capture one complete UE attach and explain every step. This is the reference all other scenarios compare against.

## Run

```bash
docker compose stop ue
make capture NAME=01-baseline &          # or run in a second terminal
sleep 2 && docker compose up -d ue && sleep 10
docker compose exec ue ping -c 3 -I uesimtun0 1.1.1.1
# stop the capture with Ctrl+C (or: docker compose --profile capture stop capture)
```

## What to look for (Wireshark filter: `ngap || nas-5gs || pfcp || gtp || http2`)

Frame numbers from the reference capture (pending):

| Step | Message | Interface | Frame # | Notes |
|------|---------|-----------|---------|-------|
| 1 | NG Setup Request/Response | N2 | – | gNB ↔ AMF association |
| 2 | Registration Request (SUCI / 5G-GUTI) | N1 in N2 | – | which identity is sent? |
| 3 | `Nausf_UEAuthentication` / `Nudm_UEAU` | SBI | – | AMF → AUSF → UDM via SCP |
| 4 | Authentication Request / Response (5G-AKA) | N1 | – | RAND, AUTN, RES* |
| 5 | Security Mode Command / Complete | N1 | – | **which NEA/NIA selected?** |
| 6 | Registration Accept / Complete | N1 | – | 5G-GUTI assigned |
| 7 | PDU Session Establishment Request | N1 | – | DNN `internet`, S-NSSAI SST 1 |
| 8 | PFCP Session Establishment | N4 | – | SMF programs UPF rules |
| 9 | PDU Session Resource Setup | N2 | – | UPF N3 address + TEID to gNB |
| 10 | ICMP inside GTP-U | N3 | – | user plane works |

## Planned outputs

- A sequence diagram (Mermaid) of the observed flow.
- `captures/samples/01-baseline.pcap` (small, no secrets — it is a lab).
- 3–5 lines: total registration time, number of SBI calls, anything surprising.
