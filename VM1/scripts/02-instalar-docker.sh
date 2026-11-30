#!/usr/bin/env bash
# VM1: instala Docker Engine (repo oficial) y aplica .docker/daemon.json
# Uso: sudo ./02-instalar-docker.sh
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)"
[[ $EUID -eq 0 ]] || { echo "Ejecuta con sudo"; exit 1; }

if ! command -v docker &>/dev/null; then
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  chmod a+r /etc/apt/keyrings/docker.asc
  . /etc/os-release
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu ${VERSION_CODENAME} stable" \
    > /etc/apt/sources.list.d/docker.list
  apt-get update -y
  apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi

install -m 644 "$DIR/.docker/daemon.json" /etc/docker/daemon.json
systemctl enable --now docker
systemctl restart docker

if [[ -n "${SUDO_USER:-}" ]]; then
  usermod -aG docker "$SUDO_USER"
  echo "Usuario $SUDO_USER agregado al grupo docker -> cierra sesión y vuelve a entrar."
fi
docker info --format 'Docker {{.ServerVersion}} | insecure registries: {{.RegistryConfig.IndexConfigs}}' | cut -c1-200
