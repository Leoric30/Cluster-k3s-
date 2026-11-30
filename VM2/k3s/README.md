# K3s — VM2 (agente / worker)

VM2 ejecuta `k3s agent`: kubelet, containerd, kube-proxy y flannel. **No** tiene API server propio:
recibe órdenes del servidor en `https://192.168.56.10:6443`.

## Archivos

| Archivo en este repo | Destino en la VM |
|---|---|
| `../etc/rancher/k3s/config.yaml` | `/etc/rancher/k3s/config.yaml` (server + token + labels) |
| `../etc/rancher/k3s/registries.yaml` | `/etc/rancher/k3s/registries.yaml` |
| `manifests/*.yaml` | `kubectl apply -f manifests/` (con el kubeconfig copiado de VM1) |

## Manifiestos de VM2

| Archivo | Recurso | Nodo |
|---|---|---|
| `00-namespace.yaml` | Namespace `lab` (idéntico al de VM1; aplicar dos veces no pasa nada) | — |
| `10-postgres-secret.yaml` | Secret con usuario/clave de la BD | — |
| `11-postgres.yaml` | Service headless + StatefulSet `postgres` + PVC 1Gi | backend-vm |
| `12-postgres-networkpolicy.yaml` | Solo `app=backend` llega al 5432 | — |
| `20-backend-configmap.yaml` | `DB_HOST`, `DB_PORT`, `APP_VERSION` | — |
| `21-backend-deployment.yaml` | Deployment `backend` (2 réplicas FastAPI) | backend-vm |
| `22-backend-service.yaml` | Service `backend` (ClusterIP :8000) | — |

El ConfigMap `postgres-init` se genera desde `../postgres/init.sql` en `scripts/06-desplegar.sh`.

## Rutas importantes dentro de la VM

```bash
sudo cat /etc/rancher/k3s/config.yaml
sudo cat /var/lib/rancher/k3s/agent/etc/containerd/config.toml   # incluye el mirror del registry
cat /run/flannel/subnet.env                                       # FLANNEL_SUBNET=10.42.1.1/24
sudo ls /var/lib/rancher/k3s/storage/                             # volúmenes de local-path (PostgreSQL)
systemctl status k3s-agent
sudo journalctl -u k3s-agent -f
sudo k3s crictl ps                                                # contenedores de los pods en este nodo
```

## Desinstalar

```bash
/usr/local/bin/k3s-agent-uninstall.sh
# y en VM1:  kubectl delete node backend-vm
```
