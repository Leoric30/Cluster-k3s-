# VM2 · `backend-vm` · 192.168.56.11

**Rol:** agente K3s (worker) + backend FastAPI + PostgreSQL + agente Jenkins (opcional).

```
VM2/
├── README.md
├── etc/
│   ├── hostname · hosts
│   ├── netplan/60-hostonly.yaml  (IP fija 192.168.56.11)
│   └── rancher/k3s/
│       ├── config.yaml           (server: https://192.168.56.10:6443 + token)
│       └── registries.yaml
├── .docker/daemon.json
├── k3s/manifests/                → postgres (secret, statefulset, networkpolicy) + backend
├── backend/                      → FastAPI (Dockerfile, app/, tests/)
├── postgres/init.sql
├── jenkins/                      → agente Jenkins (opcional)
└── scripts/                      → 01…06 en orden + estado.sh
```

## Qué corre aquí

| Componente | Dónde | Puerto |
|---|---|---|
| k3s agent (kubelet, containerd, flannel) | systemd `k3s-agent` | 10250 |
| backend ×2 (FastAPI/uvicorn) | pods en ns `lab` | 8000 (interno) |
| PostgreSQL 16 | pod `postgres-0` + PVC | 5432 (interno) |
| Jenkins agente | contenedor Docker | — (sale hacia VM1:8080) |

## Pasos (VM1 ya debe tener K3s y el registry)

```bash
cd ~/VM2/scripts
sudo ./01-preparar-sistema.sh             # hostname backend-vm, IP .11
sudo ./02-instalar-docker.sh              # → exit y vuelve a entrar
sudo ./03-unir-al-cluster.sh              # k3s agent
./04-kubeconfig-desde-vm1.sh <usuario_vm1>
./05-build-push-backend.sh
./06-desplegar.sh
./estado.sh
```

## Archivos para inspeccionar con `cat`

```bash
cat /etc/hostname                          # backend-vm
cat /etc/hosts
sudo cat /etc/netplan/60-hostonly.yaml
sudo cat /etc/rancher/k3s/config.yaml
sudo cat /etc/rancher/k3s/registries.yaml
cat ~/.kube/config                         # copiado de VM1 (server: 192.168.56.10)
cat /run/flannel/subnet.env
cat /etc/docker/daemon.json
cat ~/VM2/postgres/init.sql
```

## Recursos recomendados de la VM

- 2 vCPU, **2 GB RAM**, 20 GB de disco.
- Adaptador 1: NAT · Adaptador 2: Host-only `vboxnet0`.
