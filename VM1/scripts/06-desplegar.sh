#!/usr/bin/env bash
# VM1: aplica los manifiestos del frontend + Ingress + dashboard de Traefik.
# Uso: ./06-desplegar.sh [tag]     (sin tag usa el último construido o :latest)
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)"
IMAGE="192.168.56.10:5000/lab/frontend"
TAG="${1:-$(cat "$DIR/.ultimo-tag-frontend" 2>/dev/null || echo latest)}"

kubectl apply -f "$DIR/k3s/manifests/"
kubectl -n lab set image deployment/frontend frontend="$IMAGE:$TAG"
kubectl -n lab rollout status deployment/frontend --timeout=180s

echo "==> Dashboard de Traefik"
until kubectl get crd ingressroutes.traefik.io &>/dev/null; do echo "   esperando CRDs de Traefik..."; sleep 5; done
kubectl apply -f "$DIR/traefik/dashboard-ingressroute.yaml"

kubectl -n lab get deploy,pods,svc,ingress -o wide
echo
echo "Abre http://192.168.56.10   (el backend aparece cuando VM2 despliegue el suyo)"
