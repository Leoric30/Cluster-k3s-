#!/usr/bin/env bash
# VM2: instala K3s en modo AGENTE y se une al servidor de VM1.
# Uso: sudo ./03-unir-al-cluster.sh
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)"
IFACE="${IFACE:-enp0s8}"
K3S_VERSION="${K3S_VERSION:-v1.31.4+k3s1}"   # misma versión que el servidor
[[ $EUID -eq 0 ]] || { echo "Ejecuta con sudo"; exit 1; }

echo "==> Comprobando el API server de VM1 (192.168.56.10:6443)"
if ! timeout 3 bash -c '</dev/tcp/192.168.56.10/6443' 2>/dev/null; then
  echo "No hay conexión a 192.168.56.10:6443. ¿Corriste 03-instalar-k3s-server.sh en VM1? ¿firewall?"; exit 1
fi

echo "==> Configuración en /etc/rancher/k3s/"
install -d /etc/rancher/k3s
sed "s/enp0s8/$IFACE/" "$DIR/etc/rancher/k3s/config.yaml" > /etc/rancher/k3s/config.yaml
chmod 600 /etc/rancher/k3s/config.yaml
install -m 600 "$DIR/etc/rancher/k3s/registries.yaml" /etc/rancher/k3s/registries.yaml

echo "==> Instalando K3s $K3S_VERSION (agent)"
curl -sfL https://get.k3s.io | INSTALL_K3S_VERSION="$K3S_VERSION" sh -s - agent

systemctl --no-pager status k3s-agent | head -5
echo
echo "Verifica en VM1:  kubectl get nodes -o wide   (backend-vm debe aparecer Ready en ~30 s)"
