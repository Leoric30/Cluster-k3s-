#!/usr/bin/env bash
# Foto rápida del clúster desde VM1.
set -uo pipefail
line() { printf '\n\033[1m== %s ==\033[0m\n' "$1"; }
line "Nodos";            kubectl get nodes -o wide -L lab.cluster/rol
line "Pods de la app";   kubectl -n lab get pods -o wide
line "Services/Ingress"; kubectl -n lab get svc,ingress
line "Traefik";          kubectl -n kube-system get pods,svc -l app.kubernetes.io/name=traefik -o wide
line "PVC";              kubectl -n lab get pvc
line "Registry";         curl -s http://192.168.56.10:5000/v2/_catalog; echo
line "HTTP";
for u in / /frontend-info /api/health /api/info; do
  printf '%-16s %s\n' "$u" "$(curl -s -o /dev/null -w '%{http_code}' "http://192.168.56.10$u")"
done
line "Recursos (metrics-server)"; kubectl top nodes 2>/dev/null || echo "(metrics aún no disponibles)"
