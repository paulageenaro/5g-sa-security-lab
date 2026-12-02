# 06 · NTN latency emulation

**Question:** how do satellite round-trip times affect 5G registration and PDU session setup — and what does that imply for timers and security in 5G NTN (3GPP Rel-17+)?

## Delay model

Transparent ("bent-pipe") payload: UE → satellite → ground gateway (gNB). Round-trip time on the radio side ≈ 4 × slant range / c. Computed for 90° (zenith) and 10° (worst-case) elevation:

| Orbit | Altitude | RTT @ 90° | RTT @ 10° |
|-------|----------|-----------|-----------|
| LEO | 600 km | 8.0 ms | **25.8 ms** |
| LEO | 1 200 km | 16.0 ms | **41.8 ms** |
| MEO | 8 000 km | 106.7 ms | **157.8 ms** |
| GEO | 35 786 km | 477.5 ms | **541.5 ms** |

The 10° values match the worst-case figures used in 3GPP TR 38.821 for LEO-600 and GEO.

## Run

```bash
make ntn          # sweeps 0, 26, 42, 158, 541 ms
cat logs/ntn-results.txt
```

`scripts/ntn-delay.sh` starts a fresh UE (`imsi-...003`), adds the RTT with `tc netem` on its link to the gNB, and measures time to *Registration is successful* and *PDU Session establishment is successful*. Run each value 5 times and plot mean ± std.

## Important limitation

UERANSIM is **not NTN-aware**: it simulates no PHY/MAC (no timing advance, HARQ, Doppler, K_offset). This experiment measures the impact of latency on **NAS/NGAP procedures only**. State this clearly in any write-up.

## Discussion points (security & ops)

- **Timers:** which NAS timers (e.g. T3510 for registration) leave enough margin at GEO RTT plus core processing? What breaks if they are too short?
- **GNSS dependency:** Rel-17 NTN UEs use their GNSS position/time to pre-compensate delay and Doppler → GNSS jamming/spoofing becomes a 5G availability and integrity risk.
- **Feeder link & regenerative payloads:** if the gNB (or part of it) flies on the satellite, N2/N3 cross the feeder/inter-satellite links and must be protected (IPsec/DTLS per TS 33.501 network domain security).
- **Large beams:** one cell can span hundreds of km — broadcast information and paging are observable over a very wide area; network-verified UE location matters for regulation and lawful intercept.
