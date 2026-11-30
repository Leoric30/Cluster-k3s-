#!/usr/bin/env bash
# VM2: construye la imagen del backend y la sube al registry de VM1.
# Uso: ./05-build-push-backend.sh [tag]
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)"
IMAGE="192.168.56.10:5000/lab/backend"
TAG="${1:-$(date +%Y%m%d-%H%M%S)}"

docker build -t "$IMAGE:$TAG" -t "$IMAGE:latest" "$DIR/backend"
docker push "$IMAGE:$TAG"
docker push "$IMAGE:latest"
echo "$TAG" > "$DIR/.ultimo-tag-backend"
echo "Publicado $IMAGE:$TAG  ->  ./06-desplegar.sh $TAG"
