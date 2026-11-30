#!/usr/bin/env bash
# VM2: despliega PostgreSQL + backend (necesita ~/.kube/config, ver 04).
# Uso: ./06-desplegar.sh [tag]
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)"
IMAGE="192.168.56.10:5000/lab/backend"
TAG="${1:-$(cat "$DIR/.ultimo-tag-backend" 2>/dev/null || echo latest)}"

kubectl apply -f "$DIR/k3s/manifests/00-namespace.yaml"
kubectl -n lab create configmap postgres-init \
  --from-file=init.sql="$DIR/postgres/init.sql" --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f "$DIR/k3s/manifests/"

echo "==> Esperando a PostgreSQL"
kubectl -n lab rollout status statefulset/postgres --timeout=300s

echo "==> Backend $IMAGE:$TAG"
kubectl -n lab set image deployment/backend backend="$IMAGE:$TAG"
kubectl -n lab rollout status deployment/backend --timeout=180s

kubectl -n lab get pods,svc,pvc -o wide
echo
curl -s http://192.168.56.10/api/info | jq . || true
