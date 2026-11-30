# Backend (VM2)

API en **FastAPI** (Python 3.12) que guarda notas en PostgreSQL.

```
backend/
├── Dockerfile · .dockerignore
├── requirements.txt · requirements-dev.txt
├── app/
│   ├── main.py   # endpoints
│   └── db.py     # pool de conexiones (psycopg 3)
└── tests/test_health.py
```

| Método | Ruta | Descripción |
|---|---|---|
| GET | `/api/health` | liveness (no toca la BD) → muestra el pod que respondió |
| GET | `/api/ready` | readiness (503 si no hay BD) |
| GET | `/api/info` | pod, nodo, IP y datos de PostgreSQL |
| GET | `/api/notas` | últimas 50 notas |
| POST | `/api/notas` | `{"texto": "..."}` |
| DELETE | `/api/notas/{id}` | borra una nota |
| GET | `/api/docs` | Swagger UI |

Variables de entorno: `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `APP_VERSION`,
`POD_NAME`, `NODE_NAME`, `POD_IP` (las define `../k3s/manifests/21-backend-deployment.yaml`).

## Construir y publicar

```bash
~/VM2/scripts/05-build-push-backend.sh [tag]
```

## Pruebas

```bash
cd ~/VM2/backend
docker run --rm -v "$PWD":/src -w /src python:3.12-slim \
  sh -c "pip install -q -r requirements-dev.txt && pytest -q"
```

## Probar desde cualquier lado

```bash
curl http://192.168.56.10/api/info | jq
curl -X POST http://192.168.56.10/api/notas -H 'Content-Type: application/json' -d '{"texto":"hola"}'
```
