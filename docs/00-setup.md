# 00 · Setup

## Host requirements

| Item | Why |
|------|-----|
| Linux (native or VM: VirtualBox/UTM/VMware with Ubuntu 22.04/24.04) | N2 runs NGAP over **SCTP**; the containers use the *host* kernel's SCTP stack |
| Docker Engine + Compose v2 | `docker compose version` must work |
| 2+ vCPU, 4 GB RAM, ~6 GB disk | image build compiles Open5GS and UERANSIM from source |
| Wireshark on the machine where you analyse captures | any OS is fine for analysis |

**Why not WSL2 / Docker Desktop?** Their kernels may not ship SCTP, and the AMF aborts at start-up with `Protocol not supported`. If you only have Windows/macOS, use a Linux VM.

Check SCTP before anything else:

```bash
sudo modprobe sctp && lsmod | grep sctp     # must print a line
```

## IP plan (`br-5glab`, 10.33.33.0/24)

| Node | IP | Interfaces |
|------|----|-----------|
| MongoDB | .2 | UDR/PCF backend |
| NRF | .10 | SBI :7777 |
| SCP | .11 | SBI :7777 (indirect communication proxy) |
| AUSF / UDM / UDR | .12 / .13 / .14 | SBI |
| PCF / NSSF / BSF | .15 / .16 / .17 | SBI |
| SMF | .18 | SBI, N4 (PFCP :8805) |
| UPF | .19 | N4, N3 (GTP-U :2152), N6 (`ogstun`, NAT) |
| AMF | .20 | SBI, N2 (NGAP/SCTP :38412) |
| gNB | .30 | N2, N3, radio link sim (UDP :4997) |
| UEs | .40 – .44 | ue, ue-suci, ue-rogue, ue-wrongkey, ue-ntn |
| attacker | .66 | Scenario 05 only |
| UE data subnet | 10.45.0.0/16 | addresses handed out to `uesimtun0` |

PLMN: **MCC 001 / MNC 01** (ITU test network). Slice: SST 1.

## First run

```bash
make setup && make build && make up
docker compose ps                 # all core services "running"
docker compose logs amf | grep "Number of gNBs"   # expect: [Added] Number of gNBs is now 1
make provision
make ue && sleep 5 && make status
```

Expected in `make status`: `Initial Registration is successful`, `PDU Session establishment is successful`, and a successful ping through `uesimtun0`.

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| AMF exits: `socket create ... Protocol not supported` | no SCTP in host kernel | `sudo modprobe sctp`; use a real Linux kernel |
| UDM exits at start | SUCI keys missing | `./scripts/gen-hnet-keys.sh` |
| UE: `Registration Reject` for imsi-...001 | subscriber not provisioned | `make provision` then `docker compose restart ue` |
| No ping through `uesimtun0` | UPF NAT / forwarding | `docker compose logs upf`; check `iptables -t nat -S` inside UPF |
| `make capture`: `br-5glab: No such device` | lab not up yet | `make up` first |
| UE exits: `Socket could not be created: Address family not supported` | IPv6 disabled in host kernel (`ipv6.disable=1`) | UERANSIM opens an IPv6 UDP socket at start; re-enable IPv6 in the kernel |
| Build fails in freeDiameter: `library 'idn' not found` | upstream dep list incomplete | already fixed in our Dockerfile (`libidn-dev`) |
