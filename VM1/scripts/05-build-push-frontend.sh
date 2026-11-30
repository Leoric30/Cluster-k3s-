#!/usr/bin/env bash
# VM1: construye la imagen del frontend y la sube al registry.
# Uso: ./05-build-push-frontend.sh [tag]
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)"
IMAGE="192.168.56.10:5000/lab/frontend"
TAG="${1:-$(date +%Y%m%d-%H%M%S)}"

docker build -t "$IMAGE:$TAG" -t "$IMAGE:latest" "$DIR/frontend"
docker push "$IMAGE:$TAG"
docker push "$IMAGE:latest"
echo "$TAG" > "$DIR/.ultimo-tag-frontend"
echo "Publicado $IMAGE:$TAG  ->  ./06-desplegar.sh $TAG"
