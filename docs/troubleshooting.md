# Problemas comunes

| Síntoma | Causa probable | Solución |
|---|---|---|
| `backend-vm` no aparece en `kubectl get nodes` | Token distinto, firewall, o VM2 no llega a VM1 | `sudo journalctl -u k3s-agent -f` en VM2; compara `token:` en ambos `config.yaml`; `nc -zv 192.168.56.10 6443` |
| Nodo aparece con INTERNAL-IP `10.0.2.15` | K3s tomó la interfaz NAT | Revisa `node-ip` y `flannel-iface` en `/etc/rancher/k3s/config.yaml`; `sudo systemctl restart k3s` / `k3s-agent` |
| Frontend funciona pero `/api` da 504/Bad Gateway | Tráfico VXLAN entre nodos bloqueado (mismo problema de arriba) | Ambas VMs deben usar la interfaz host-only; abrir UDP 8472 |
| `ImagePullBackOff` en pods | Falta `registries.yaml` o el registry no está arriba | `curl 192.168.56.10:5000/v2/_catalog`; `sudo cat /etc/rancher/k3s/registries.yaml`; reinicia k3s/k3s-agent tras cambiarlo |
| `docker push` → `http: server gave HTTP response to HTTPS client` | Falta `insecure-registries` en Docker | `sudo cp ~/VMx/.docker/daemon.json /etc/docker/ && sudo systemctl restart docker` |
| Pods `Pending` | Ningún nodo cumple el `nodeSelector`, o nodo cordoned | `kubectl -n lab describe pod <pod>` → sección *Events*; `kubectl get nodes -L lab.cluster/rol` |
| backend `0/1 READY` | PostgreSQL no disponible (readiness `/api/ready` falla) | `kubectl -n lab logs postgres-0`; `kubectl -n lab logs deploy/backend` |
| Tabla `notas` no existe | El volumen ya existía antes de crear el ConfigMap `postgres-init` | Borra StatefulSet y PVC (ver `VM2/postgres/README.md`) y redepliega |
| `/` responde 404 de Traefik | Ingress no creado o frontend sin endpoints | `kubectl -n lab get ingress,endpoints` |
| Dashboard de Traefik 404 | Falta la entrada en `/etc/hosts` de Fedora o el IngressRoute | `curl -H 'Host: traefik.lab.local' http://192.168.56.10/dashboard/` |
| `kubectl` en VM2: `connection refused 127.0.0.1:6443` | kubeconfig sin editar | `./04-kubeconfig-desde-vm1.sh` (cambia la IP a 192.168.56.10) |
| `permission denied ... docker.sock` | Tu usuario aún no tiene el grupo docker activo | Cierra sesión y vuelve a entrar |
| Agente Jenkins no conecta | Secreto vencido o Jenkins abajo | `./obtener-secreto.sh` de nuevo; `docker compose logs jenkins-agent` |
| Todo lento / pods `OOMKilled` | Poca RAM en las VMs | Apaga Jenkins (`docker compose stop`), sube RAM a 2–3 GB |
| Pods en VM2 sin internet / reglas raras | Docker pone `iptables FORWARD DROP` | Normalmente K3s agrega sus reglas; si falla: `sudo iptables -P FORWARD ACCEPT` |

## Comandos de diagnóstico

```bash
kubectl get events -A --sort-by=.lastTimestamp | tail -20
kubectl -n lab describe pod <pod>
sudo journalctl -u k3s -n 100        # VM1
sudo journalctl -u k3s-agent -n 100  # VM2
sudo k3s check-config
```

## Empezar de cero

```bash
# VM2
/usr/local/bin/k3s-agent-uninstall.sh
# VM1
kubectl delete node backend-vm 2>/dev/null; /usr/local/bin/k3s-uninstall.sh
```
