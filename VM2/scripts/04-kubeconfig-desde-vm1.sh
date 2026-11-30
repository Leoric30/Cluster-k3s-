#!/usr/bin/env bash
# VM2: copia el kubeconfig de VM1 para poder usar kubectl desde aquí.
# El agente NO necesita esto para funcionar; es para que TÚ administres el clúster desde VM2.
# Uso: ./04-kubeconfig-desde-vm1.sh <usuario_en_vm1>
set -euo pipefail
U="${1:?Uso: $0 <usuario_en_vm1>}"
mkdir -p ~/.kube
scp "$U@192.168.56.10:/etc/rancher/k3s/k3s.yaml" ~/.kube/config
sed -i 's#https://127.0.0.1:6443#https://192.168.56.10:6443#' ~/.kube/config
chmod 600 ~/.kube/config

# k3s instala su kubectl en /usr/local/bin/kubectl (symlink a k3s). Ese kubectl usa ~/.kube/config si existe.
kubectl get nodes -o wide
