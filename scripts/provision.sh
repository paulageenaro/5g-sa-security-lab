#!/usr/bin/env bash
# Loads scripts/subscribers.js into the lab MongoDB.
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose exec -T mongo mongosh --quiet mongodb://localhost/open5gs /scripts/subscribers.js
