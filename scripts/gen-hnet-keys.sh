#!/usr/bin/env bash
# Generates the Home Network (HN) key pairs used for SUCI concealment
# (TS 33.501 Annex C) and injects the Profile A public key into ue-suci.yaml.
# Private keys stay in config/open5gs/hnet/ (git-ignored).
set -euo pipefail
cd "$(dirname "$0")/.."

HNET=config/open5gs/hnet
UE_SUCI=config/ueransim/ue-suci.yaml
mkdir -p "$HNET"

if [[ ! -f $HNET/curve25519-1.key ]]; then
  openssl genpkey -algorithm X25519 -out "$HNET/curve25519-1.key"
  echo "[+] generated $HNET/curve25519-1.key (ECIES Profile A)"
fi
if [[ ! -f $HNET/secp256r1-2.key ]]; then
  openssl ecparam -name prime256v1 -genkey -conv_form compressed \
    -out "$HNET/secp256r1-2.key"
  echo "[+] generated $HNET/secp256r1-2.key (ECIES Profile B)"
fi
chmod 644 "$HNET"/*.key   # readable by the containers; never commit them

# Raw 32-byte X25519 public key = last 32 bytes of the DER SubjectPublicKeyInfo
PUB_A=$(openssl pkey -in "$HNET/curve25519-1.key" -pubout -outform DER \
        | tail -c 32 | od -An -v -tx1 | tr -d ' \n')
# Compressed 33-byte secp256r1 public key (for reference / Profile B tests)
PUB_B=$(openssl ec -in "$HNET/secp256r1-2.key" -pubout -conv_form compressed \
        -outform DER 2>/dev/null | tail -c 33 | od -An -v -tx1 | tr -d ' \n')

sed -i "s/^homeNetworkPublicKey:.*/homeNetworkPublicKey: '${PUB_A}'/" "$UE_SUCI"

echo "[+] Profile A public key (id 1): $PUB_A"
echo "[+] Profile B public key (id 2): $PUB_B"
echo "[+] $UE_SUCI updated"
