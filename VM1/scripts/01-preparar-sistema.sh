#!/usr/bin/env bash
# VM1: hostname, /etc/hosts, IP fija en la red host-only y paquetes base.
# Uso: sudo ./01-preparar-sistema.sh            (IFACE=enp0s8 por defecto)
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)"
IFACE="${IFACE:-enp0s8}"
IP="192.168.56.10"
[[ $EUID -eq 0 ]] || { echo "Ejecuta con sudo"; exit 1; }

echo "==> Hostname"
hostnamectl set-hostname "$(cat "$DIR/etc/hostname")"

echo "==> /etc/hosts (bloque cluster-lab)"
sed -i '/# >>> cluster-lab/,/# <<< cluster-lab/d' /etc/hosts
sed -n '/# >>> cluster-lab/,/# <<< cluster-lab/p' "$DIR/etc/hosts" >> /etc/hosts

echo "==> Red host-only en $IFACE"
if ! ip link show "$IFACE" &>/dev/null; then
  echo "La interfaz $IFACE no existe. Revisa 'ip -br a' y ejecuta: sudo IFACE=<nombre> $0"; exit 1
fi
if ip -4 addr show "$IFACE" | grep -q "$IP/"; then
  echo "    $IFACE ya tiene $IP, no se toca netplan"
else
  sed "s/enp0s8/$IFACE/" "$DIR/etc/netplan/60-hostonly.yaml" > /etc/netplan/60-hostonly.yaml
  chmod 600 /etc/netplan/60-hostonly.yaml
  netplan apply
fi

echo "==> Paquetes base"
apt-get update -y
apt-get install -y curl ca-certificates gnupg jq git nano htop net-tools dnsutils

echo "==> Firewall (solo si ufw está activo)"
if ufw status | grep -q "Status: active"; then
  ufw allow 22/tcp
  ufw allow 6443/tcp        # API de Kubernetes (agentes y kubectl)
  ufw allow 10250/tcp       # kubelet (logs/exec/metrics)
  ufw allow 8472/udp        # flannel VXLAN (red de pods entre nodos)
  ufw allow 80,443/tcp      # Traefik
  ufw allow 5000/tcp        # registry
  ufw allow 8080/tcp        # Jenkins
  ufw allow from 10.42.0.0/16   # red de pods
  ufw allow from 10.43.0.0/16   # red de services
fi

echo "Listo. hostname=$(hostname)  IP=$(ip -4 -br addr show "$IFACE")"
