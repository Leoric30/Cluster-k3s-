# Registry local (VM1)

Registry de Docker (`registry:2`) en `192.168.56.10:5000`, sin TLS (solo laboratorio).

```bash
cd ~/VM1/registry && docker compose up -d            # o ~/VM1/scripts/04-levantar-registry.sh
curl http://192.168.56.10:5000/v2/_catalog           # {"repositories":["lab/backend","lab/frontend"]}
curl http://192.168.56.10:5000/v2/lab/frontend/tags/list
```

Para que funcione sin TLS hay que declararlo como "inseguro" en **dos** lugares de **cada** VM:

| Quién | Archivo | Para qué |
|---|---|---|
| Docker | `/etc/docker/daemon.json` (`../.docker/daemon.json`) | `docker push` / `docker pull` |
| K3s (containerd) | `/etc/rancher/k3s/registries.yaml` | que los pods puedan descargar la imagen |
