# Traefik (VM1)

K3s trae **Traefik** instalado por defecto como *Ingress Controller*: es el único punto de entrada HTTP
del clúster (puertos 80/443 de `192.168.56.10`).

```
Navegador ──► 192.168.56.10:80 ──► svclb-traefik (ServiceLB) ──► pod traefik
                                                       ├─ /api/* ──► Service backend  ──► pods en backend-vm
                                                       └─ /*     ──► Service frontend ──► pods en ubuntuserver
```

| Archivo | Cómo se aplica | Qué hace |
|---|---|---|
| `traefik-config.yaml` | Se copia a `/var/lib/rancher/k3s/server/manifests/` (auto-deploy) | Fija Traefik en VM1 y activa access logs |
| `dashboard-ingressroute.yaml` | `kubectl apply -f` (lo hace `scripts/06-desplegar.sh`) | Publica el dashboard en `traefik.lab.local` |

Las reglas de la aplicación están en `../k3s/manifests/20-ingress.yaml`.

## Comandos útiles

```bash
kubectl -n kube-system get pods -l app.kubernetes.io/name=traefik -o wide
kubectl -n kube-system get svc traefik                 # EXTERNAL-IP = 192.168.56.10
kubectl -n kube-system logs deploy/traefik -f          # access log
kubectl get ingress -A
kubectl get helmchartconfig -n kube-system traefik -o yaml
curl -H 'Host: traefik.lab.local' http://192.168.56.10/api/http/routers | jq '.[].rule'
```
