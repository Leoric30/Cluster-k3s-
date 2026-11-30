#!/usr/bin/env bash
# Desde Fedora (host): copia VM1/ a ubuntuserver y VM2/ a backend-vm por SSH.
# Uso: ./copiar-a-vms.sh <usuario_vm1> [usuario_vm2]
set -euo pipefail
cd "$(dirname "$0")"
U1="${1:?Uso: $0 <usuario_vm1> [usuario_vm2]}"
U2="${2:-$U1}"

copiar() {  # $1 carpeta  $2 usuario  $3 ip
  echo "==> $1  ->  $2@$3:~/$1"
  ssh "$2@$3" "rm -rf ~/$1.old; [ -d ~/$1 ] && mv ~/$1 ~/$1.old || true"
  scp -rq "$1" "$2@$3:~/"
  ssh "$2@$3" "chmod +x ~/$1/scripts/*.sh ~/$1/jenkins/*.sh 2>/dev/null; ls ~/$1"
}
copiar VM1 "$U1" 192.168.56.10
copiar VM2 "$U2" 192.168.56.11
echo "Listo. Entra con: ssh $U1@192.168.56.10  /  ssh $U2@192.168.56.11"
