# Cluster Lab · K3s en 2 VMs Ubuntu Server

Mini laboratorio para entender cómo funciona un clúster Kubernetes (K3s) repartido en dos máquinas.

```
                 Fedora (host)  192.168.56.1   →  navegador: http://192.168.56.10
                          │
          ════════════════╪════════  vboxnet0 · Host-only 192.168.56.0/24  ════════════════
                          │                                          │
 ┌────────────────────────┴───────────────────┐   ┌──────────────────┴─────────────────────┐
 │ VM1 · ubuntuserver · 192.168.56.10         │   │ VM2 · backend-vm · 192.168.56.11       │
 │ K3s SERVER (control plane)    :6443        │◄──┤ K3s AGENT (worker)                     │
 │ ┌─────────────┐                            │   │                                        │
 │ │ Traefik :80 │── /api ──────────────────────────► Service backend ─► backend ×2 (FastAPI)│
 │ │  (Ingress)  │── /   ─► frontend ×2 (Nginx)│   │                         │              │
 │ └─────────────┘                            │   │                         ▼              │
 │ registry :5000  (Docker)  ◄── push ─────────┼───┤ docker build      PostgreSQL 16 + PVC  │
 │ Jenkins  :8080  (Docker, opcional) ◄────────┼───┤ Jenkins agent (opcional)               │
 └────────────────────────────────────────────┘   └────────────────────────────────────────┘
            pods 10.42.0.0/24  ◄═══ flannel VXLAN (UDP 8472) ═══►  pods 10.42.1.0/24
```

## Distribución

| | VM1 `ubuntuserver` | VM2 `backend-vm` |
|---|---|---|
| IP host-only | 192.168.56.10 | 192.168.56.11 |
| K3s | **server** | **agent** |
| Etiqueta de nodo | `lab.cluster/rol=frontend` | `lab.cluster/rol=backend` |
| Pods | Traefik, frontend ×2, CoreDNS… | backend ×2, postgres-0 |
| Docker | registry, Jenkins | build del backend, agente Jenkins |

Los pods caen en el nodo correcto gracias a `nodeSelector: lab.cluster/rol: ...` en cada manifiesto.

## Estructura

```
Cluster/
├── README.md                 ← estás aquí
├── copiar-a-vms.sh           ← (Fedora) copia VM1/ y VM2/ a cada VM por scp
├── docs/
│   ├── ejercicios.md         ← prácticas guiadas para entender el clúster
│   └── troubleshooting.md    ← errores típicos y cómo resolverlos
├── VM1/                      ← todo lo que va en ubuntuserver  (ver VM1/README.md)
└── VM2/                      ← todo lo que va en backend-vm    (ver VM2/README.md)
```

## Requisitos en VirtualBox

Cada VM: Ubuntu Server 22.04/24.04, 2 vCPU, 2 GB RAM (VM1 3 GB con Jenkins), 20 GB disco.
- **Adaptador 1:** NAT (internet para `apt`, imágenes de Docker Hub, instalador de K3s)
- **Adaptador 2:** Host-only `vboxnet0` (red del clúster 192.168.56.0/24)
- SSH habilitado (`sudo apt install openssh-server`)

## Orden de instalación

```bash
# ── En Fedora ──────────────────────────────────────────────
cd ~/Documents/Cluster
./copiar-a-vms.sh <usuario_vm1> <usuario_vm2>

# ── En VM1 (ssh usuario@192.168.56.10) ─────────────────────
cd ~/VM1/scripts
sudo ./01-preparar-sistema.sh
sudo ./02-instalar-docker.sh          && exit   # vuelve a entrar por SSH (grupo docker)
sudo ./03-instalar-k3s-server.sh
./04-levantar-registry.sh
./05-build-push-frontend.sh
./06-desplegar.sh

# ── En VM2 (ssh usuario@192.168.56.11) ─────────────────────
cd ~/VM2/scripts
sudo ./01-preparar-sistema.sh
sudo ./02-instalar-docker.sh          && exit
sudo ./03-unir-al-cluster.sh
./04-kubeconfig-desde-vm1.sh <usuario_vm1>
./05-build-push-backend.sh
./06-desplegar.sh

# ── Comprobar ──────────────────────────────────────────────
# VM1: ./estado.sh      Navegador: http://192.168.56.10
```

> **Si VM2 todavía no tiene la IP .11** (por ejemplo, la tiene por DHCP), entra por la consola de VirtualBox
> y ejecuta primero `~/VM2/scripts/01-preparar-sistema.sh`, o copia la carpeta con la IP actual:
> `scp -r VM2 usuario@<ip_actual>:~/`.

## Jenkins (opcional)

```bash
# VM1
cd ~/VM1/jenkins && cp -n .env.example .env && docker compose up -d --build
# VM2 (cuando Jenkins de VM1 esté arriba)
cd ~/VM2/jenkins && ./obtener-secreto.sh && docker compose up -d --build
```
`http://192.168.56.10:8080` → jobs **frontend** (corre en VM1) y **backend** (corre en VM2).

## URLs

| URL | Qué es |
|---|---|
| http://192.168.56.10 | App (frontend) |
| http://192.168.56.10/api/docs | Swagger del backend |
| http://traefik.lab.local/dashboard/ | Dashboard Traefik (agrega `192.168.56.10 traefik.lab.local` a `/etc/hosts` de Fedora) |
| http://192.168.56.10:5000/v2/_catalog | Imágenes en el registry |
| http://192.168.56.10:8080 | Jenkins |

## Credenciales del laboratorio (cámbialas si quieres)

| Qué | Dónde | Valor |
|---|---|---|
| Token K3s | `VM1/etc/rancher/k3s/config.yaml` **y** `VM2/etc/rancher/k3s/config.yaml` | `lab-k3s-token-CAMBIAME` |
| PostgreSQL | `VM2/k3s/manifests/10-postgres-secret.yaml` | `lab` / `lab-pass-CAMBIAME` / db `labdb` |
| Jenkins | `VM1/jenkins/.env` | `admin` / `admin123` |

Siguiente paso: **[docs/ejercicios.md](docs/ejercicios.md)**.
