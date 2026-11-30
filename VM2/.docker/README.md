# .docker (VM2)

| Archivo | Destino | Para qué |
|---|---|---|
| `daemon.json` | `/etc/docker/daemon.json` | Hacer `docker push` de la imagen del backend al registry de VM1 (`192.168.56.10:5000`, HTTP). |

Lo aplica `scripts/02-instalar-docker.sh`. En VM2, Docker solo se usa para **construir** la imagen del backend
y para el agente de Jenkins; los pods los ejecuta el containerd de K3s.
