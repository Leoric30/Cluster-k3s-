# PostgreSQL (VM2)

PostgreSQL 16 corre como **StatefulSet** en `backend-vm`, con un volumen persistente creado por
`local-path-provisioner` (incluido en K3s).

| Pieza | Archivo |
|---|---|
| Credenciales (Secret) | `../k3s/manifests/10-postgres-secret.yaml` |
| StatefulSet + Service | `../k3s/manifests/11-postgres.yaml` |
| NetworkPolicy (solo el backend puede conectarse) | `../k3s/manifests/12-postgres-networkpolicy.yaml` |
| Script de inicio | `init.sql` → ConfigMap `postgres-init` (lo crea `scripts/06-desplegar.sh`) |

## Dónde quedan los datos físicamente

```bash
kubectl -n lab get pvc                                  # data-postgres-0  Bound  1Gi  local-path
sudo ls /var/lib/rancher/k3s/storage/                   # en VM2: pvc-<uid>_lab_data-postgres-0
```

## Conectarse

```bash
kubectl -n lab exec -it postgres-0 -- psql -U lab -d labdb
labdb=> \dt
labdb=> SELECT * FROM notas;
```

> `init.sql` solo corre si el volumen está vacío. Para reiniciar la BD desde cero:
> `kubectl -n lab delete statefulset postgres && kubectl -n lab delete pvc data-postgres-0` y vuelve a desplegar.
