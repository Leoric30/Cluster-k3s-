#!/usr/bin/env bash
# Muestra el token con el que los agentes se unen al clúster.
# K3s acepta tanto el token "corto" del config.yaml como el completo de node-token.
echo "Token corto (config.yaml):"
sudo grep '^token:' /etc/rancher/k3s/config.yaml | awk '{print "  " $2}'
echo "Token completo (incluye hash de la CA, más seguro):"
sudo cat /var/lib/rancher/k3s/server/node-token | sed 's/^/  /'
