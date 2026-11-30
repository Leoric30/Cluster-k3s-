#!/usr/bin/env bash
# Estado visto desde VM2: el agente, sus pods y la conectividad con VM1.
set -uo pipefail
line() { printf '\n\033[1m== %s ==\033[0m\n' "$1"; }
line "Servicio k3s-agent"; systemctl is-active k3s-agent
line "Subred de pods de este nodo"; cat /run/flannel/subnet.env 2>/dev/null
line "Interfaces de red de K3s"; ip -br addr | grep -E 'enp0s8|flannel|cni0'
line "Contenedores en este nodo (containerd)"; sudo k3s crictl ps 2>/dev/null | cut -c1-120
if [[ -f ~/.kube/config ]]; then
  line "Pods en backend-vm"; kubectl get pods -A -o wide --field-selector spec.nodeName=backend-vm
fi
line "Conectividad"
printf 'API 192.168.56.10:6443 ... '; timeout 3 bash -c '</dev/tcp/192.168.56.10/6443' && echo OK || echo FALLA
printf 'Registry :5000 ........... '; curl -s -m3 http://192.168.56.10:5000/v2/_catalog || echo FALLA; echo
printf 'App /api/health .......... '; curl -s -m3 http://192.168.56.10/api/health || echo FALLA; echo
