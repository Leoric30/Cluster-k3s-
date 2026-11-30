# VM1 · `ubuntuserver` · 192.168.56.10

**Rol:** servidor K3s (control plane) + Traefik (entrada) + frontend + registry + Jenkins (opcional).

```
VM1/
├── README.md
├── etc/                          → archivos de sistema (se copian a /etc)
│   ├── hostname
│   ├── hosts                     (bloque cluster-lab)
│   ├── netplan/60-hostonly.yaml  (IP fija 192.168.56.10 en enp0s8)
│   └── rancher/k3s/
│       ├── config.yaml           (configuración de k3s server)
│       └── registries.yaml       (registry HTTP para containerd)
├── .docker/daemon.json           → /etc/docker/daemon.json
├── k3s/manifests/                → namespace, frontend, ingress
├── traefik/                      → HelmChartConfig + dashboard
├── frontend/                     → Nginx + HTML/JS (Dockerfile)
├── registry/                     → registry:2 en :5000
├── jenkins/                      → Jenkins controlador (opcional)
└── scripts/                      → 01…06 en orden + estado.sh
```

## Qué corre aquí

| Componente | Dónde | Puerto |
|---|---|---|
| k3s server (API, scheduler, SQLite, CoreDNS) | systemd `k3s` | 6443 |
| Traefik (Ingress) | pod en kube-system | 80 / 443 |
| frontend ×2 (Nginx) | pods en ns `lab` | 80 (interno) |
| registry | contenedor Docker | 5000 |
| Jenkins controlador | contenedor Docker | 8080 |

## Pasos (en la VM, después de copiar la carpeta a `~/VM1`)

```bash
cd ~/VM1/scripts
sudo ./01-preparar-sistema.sh       # hostname, hosts, IP, paquetes
sudo ./02-instalar-docker.sh        # Docker + daemon.json  → luego: exit y vuelve a entrar por SSH
sudo ./03-instalar-k3s-server.sh    # K3s server
./04-levantar-registry.sh           # registry :5000
./05-build-push-frontend.sh         # imagen del frontend
./06-desplegar.sh                   # manifiestos + Ingress + dashboard Traefik
./estado.sh
```

> Si tu interfaz host-only no se llama `enp0s8` (revisa `ip -br a`): `sudo IFACE=<nombre> ./01-...` y lo mismo en `03`.

Opcional — Jenkins: ver `jenkins/README.md`.

## Archivos para inspeccionar con `cat`

```bash
cat /etc/hostname                         # ubuntuserver
cat /etc/hosts                            # bloque cluster-lab
sudo cat /etc/netplan/60-hostonly.yaml
sudo cat /etc/rancher/k3s/config.yaml
sudo cat /etc/rancher/k3s/registries.yaml
cat /etc/rancher/k3s/k3s.yaml             # kubeconfig (VM2 lo copia para usar kubectl)
sudo cat /var/lib/rancher/k3s/server/node-token
cat /etc/docker/daemon.json
cat /run/flannel/subnet.env               # FLANNEL_SUBNET=10.42.0.1/24 (VM2 tendrá 10.42.1.1/24)
```

## Recursos recomendados de la VM

- 2 vCPU, **2 GB RAM** (3 GB si usas Jenkins), 20 GB de disco.
- Adaptador 1: NAT · Adaptador 2: Host-only `vboxnet0`.
