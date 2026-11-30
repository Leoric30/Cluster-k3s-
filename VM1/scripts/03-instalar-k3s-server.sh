#!/usr/bin/env bash
# VM1: instala K3s en modo SERVIDOR usando etc/rancher/k3s/*.yaml
# Uso: sudo ./03-instalar-k3s-server.sh
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)"
IFACE="${IFACE:-enp0s8}"
K3S_VERSION="${K3S_VERSION:-v1.31.4+k3s1}"
[[ $EUID -eq 0 ]] || { echo "Ejecuta con sudo"; exit 1; }

echo "==> Configuración en /etc/rancher/k3s/"
install -d /etc/rancher/k3s
sed "s/enp0s8/$IFACE/" "$DIR/etc/rancher/k3s/config.yaml" > /etc/rancher/k3s/config.yaml
chmod 600 /etc/rancher/k3s/config.yaml
install -m 600 "$DIR/etc/rancher/k3s/registries.yaml" /etc/rancher/k3s/registries.yaml

echo "==> Instalando K3s $K3S_VERSION (server)"
curl -sfL https://get.k3s.io | INSTALL_K3S_VERSION="$K3S_VERSION" sh -s - server

echo "==> Configuración de Traefik (auto-deploy)"
install -m 644 "$DIR/traefik/traefik-config.yaml" /var/lib/rancher/k3s/server/manifests/traefik-config.yaml

echo "==> Esperando a que el nodo esté Ready"
until kubectl get node ubuntuserver 2>/dev/null | grep -q " Ready"; do sleep 3; done
kubectl get nodes -o wide

cat <<MSG

Servidor K3s listo.
  API:    https://192.168.56.10:6443
  Token:  $(grep '^token:' /etc/rancher/k3s/config.yaml | awk '{print $2}')   (el mismo va en VM2/etc/rancher/k3s/config.yaml)
Siguiente: ./04-levantar-registry.sh  y en VM2: sudo ./03-unir-al-cluster.sh
MSG
