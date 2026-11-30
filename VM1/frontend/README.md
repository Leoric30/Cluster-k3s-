# Frontend (VM1)

Sitio estático (HTML + JS) servido por **Nginx**. Muestra qué pod/nodo atendió cada petición, el estado
del backend y de PostgreSQL, y una lista de notas guardadas en la base de datos.

```
frontend/
├── Dockerfile                    # nginx:1.27-alpine
├── .dockerignore
├── nginx/default.conf.template   # /healthz, /frontend-info y archivos estáticos
└── html/ index.html · app.js · styles.css
```

- `/frontend-info` → JSON con `POD_NAME`, `NODE_NAME`, `POD_IP` (Downward API, ver `../k3s/manifests/10-frontend-deployment.yaml`).
- `/api/...` **no** lo atiende Nginx: Traefik lo manda directo al Service `backend` (VM2).

## Construir y publicar

```bash
~/VM1/scripts/05-build-push-frontend.sh          # etiqueta automática (fecha)
~/VM1/scripts/05-build-push-frontend.sh 1.0.1    # etiqueta explícita
```

## Probar localmente sin Kubernetes

```bash
cd ~/VM1/frontend
docker build -t frontend-test .
docker run --rm -p 8081:80 frontend-test
curl localhost:8081/frontend-info      # {"pod":"docker-local","nodo":"sin-kubernetes",...}
```
