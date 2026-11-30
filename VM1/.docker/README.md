# .docker (VM1)

| Archivo | Destino en la VM | Para qué |
|---|---|---|
| `daemon.json` | `/etc/docker/daemon.json` | Permite a Docker hacer `push`/`pull` al registry local `192.168.56.10:5000` sin TLS y limita el tamaño de logs. |

`scripts/02-instalar-docker.sh` lo copia automáticamente. Si lo cambias a mano:

```bash
sudo cp ~/VM1/.docker/daemon.json /etc/docker/daemon.json
sudo systemctl restart docker
docker info | grep -A2 "Insecure Registries"
```

> Ojo: Docker y K3s usan **runtimes distintos**. Docker (este archivo) se usa para *construir* imágenes y correr
> el registry/Jenkins. K3s usa su propio containerd, que se configura con `/etc/rancher/k3s/registries.yaml`.
