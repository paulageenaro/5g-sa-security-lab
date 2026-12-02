# Wireshark cheat-sheet for this lab

## One-time setup

- *Analyze → Decode As…* → TCP port **7777** → **HTTP2** (SBI is h2c, not auto-detected).
- *Preferences → Protocols → NAS-5GS* → enable **"Try to detect and decode 5G-EA0 ciphered messages"**.
- Optional: *View → Name Resolution → Edit Resolved Name* — map 10.33.33.x to NF names (or load an `/etc/hosts`-style file under *Preferences → Name Resolution*).

## Display filters

| Want | Filter |
|------|--------|
| All 5G signalling | `ngap \|\| nas-5gs \|\| pfcp \|\| http2` |
| N2 only | `ngap` |
| NAS registration request | `nas-5gs.mm.message_type == 0x41` |
| Authentication request / response | `nas-5gs.mm.message_type == 0x56 \|\| nas-5gs.mm.message_type == 0x57` |
| Security Mode Command | `nas-5gs.mm.message_type == 0x5d` |
| Registration reject | `nas-5gs.mm.message_type == 0x44` |
| SBI calls to NRF | `http2 && ip.dst == 10.33.33.10` |
| N4 (PFCP) | `pfcp` |
| User plane | `gtp` |

## Useful views

- *Telephony → SCTP → Analyse this association* (N2).
- *Statistics → Flow Graph* with "Limit to display filter" → instant sequence diagram for docs/01.
- *Statistics → HTTP2* → SBI call counts per NF.
