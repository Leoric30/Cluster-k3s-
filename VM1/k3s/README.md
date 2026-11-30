# K3s — VM1 (servidor / control plane)

VM1 ejecuta `k3s server`: API server, scheduler, controller-manager, base de datos del clúster (SQLite
embebido), CoreDNS, Traefik, ServiceLB, local-path-provisioner y metrics-server. **También** ejecuta
cargas de trabajo (los pods del frontend).

## Archivos

| Archivo en este repo | Destino en la VM |
|---|---|
| `../etc/rancher/k3s/config.yaml` | `/etc/rancher/k3s/config.yaml` |
| `../etc/rancher/k3s/registries.yaml` | `/etc/rancher/k3s/registries.yaml` |
| `../traefik/traefik-config.yaml` | `/var/lib/rancher/k3s/server/manifests/` |
| `manifests/*.yaml` | se aplican con `kubectl apply -f manifests/` |

## Manifiestos de VM1

| Archivo | Recurso | Nodo |
|---|---|---|
| `00-namespace.yaml` | Namespace `lab` | — |
| `10-frontend-deployment.yaml` | Deployment `frontend` (2 réplicas, Nginx) | ubuntuserver |
| `11-frontend-service.yaml` | Service `frontend` (ClusterIP :80) | — |
| `20-ingress.yaml` | Ingress `/` → frontend, `/api` → backend | Traefik en ubuntuserver |

## Rutas importantes dentro de la VM (para `cat` / `ls`)

```bash
sudo cat /etc/rancher/k3s/config.yaml                 # configuración del servidor
cat /etc/rancher/k3s/k3s.yaml                         # kubeconfig (credenciales de admin)
sudo cat /var/lib/rancher/k3s/server/node-token       # token completo para unir agentes
sudo ls /var/lib/rancher/k3s/server/manifests/        # auto-deploy (coredns, traefik, ...)
sudo ls /var/lib/rancher/k3s/agent/containerd/        # runtime de contenedores de K3s
sudo cat /var/lib/rancher/k3s/agent/etc/containerd/config.toml   # generado desde registries.yaml
cat /run/flannel/subnet.env                           # subred de pods asignada a este nodo
systemctl status k3s                                  # servicio
sudo journalctl -u k3s -f                             # logs del servidor
```

## Comandos de diagnóstico

```bash
kubectl get nodes -o wide --show-labels
kubectl get pods -A -o wide
sudo k3s crictl ps                 # contenedores vistos por containerd (no por Docker)
sudo k3s crictl images
sudo k3s check-config
```

## Desinstalar

```bash
/usr/local/bin/k3s-uninstall.sh
```
