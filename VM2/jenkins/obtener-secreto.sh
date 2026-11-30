#!/usr/bin/env bash
# Pide al Jenkins de VM1 el secreto del nodo "backend-vm" y lo guarda en .env
# Uso: ./obtener-secreto.sh [usuario] [contraseña]
set -euo pipefail
cd "$(dirname "$0")"
USR="${1:-admin}"
PASS="${2:-}"
[[ -n "$PASS" ]] || read -rsp "Contraseña de Jenkins ($USR): " PASS; echo
SECRET=$(curl -fsS -u "$USR:$PASS" "http://192.168.56.10:8080/computer/backend-vm/jenkins-agent.jnlp" \
         | grep -oE '[a-f0-9]{64}' | head -1)
[[ -n "$SECRET" ]] || { echo "No se pudo obtener el secreto (¿Jenkins arriba? ¿usuario/clave?)"; exit 1; }
cp -n .env.example .env 2>/dev/null || true
sed -i "s/^JENKINS_SECRET=.*/JENKINS_SECRET=$SECRET/" .env
echo "Secreto guardado en $(pwd)/.env  ->  docker compose up -d --build"
