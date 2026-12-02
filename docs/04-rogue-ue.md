# 04 · Rogue and cloned UEs

**Question:** how does the 5G core react to (a) a UE whose SUPI it does not know, and (b) a UE that claims a valid SUPI but holds the wrong long-term key K (a "clone" without the secret)?

| Profile | SUPI | Key K | Expectation to verify |
|---------|------|-------|-----------------------|
| `ue-rogue` | imsi-001010000000099 (not in UDR) | lab key | rejected before/at authentication |
| `ue-wrongkey` | imsi-001010000000001 (valid) | `0011…EEFF` (wrong) | authentication fails |

## Run

```bash
make capture NAME=04-rogue
make attacks
sleep 15
docker compose logs ue-rogue ue-wrongkey | grep -Ei "reject|fail|mismatch"
docker compose logs amf ausf udm | grep -Ei "reject|fail|cannot|not found" | tail -20
```

## Record

| | ue-rogue | ue-wrongkey |
|---|---|---|
| Last NAS message sent by the network | – | – |
| 5GMM cause value | – | – |
| Which NF detected the problem (AMF/AUSF/UDM/UDR)? | – | – |
| Did the UE detect anything itself? (UERANSIM: `AUTN validation MAC mismatch`) | – | – |

**Open question:** in 5G-AKA the **UE also authenticates the network** (AUTN/MAC). With the wrong K, who notices first — the UE or the core? What does that imply for fake base stations?

**Detection idea:** a burst of Authentication Failure (cause #20 "MAC failure") or Registration Reject from one gNB is an IoC. Write it as a Wireshark/Zeek/Suricata rule.
