#!/usr/bin/env bash
# VM1: levanta el registry de imágenes en 192.168.56.10:5000
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)"
docker compose -f "$DIR/registry/docker-compose.yml" up -d
sleep 2
echo "Catálogo: $(curl -s http://192.168.56.10:5000/v2/_catalog)"
