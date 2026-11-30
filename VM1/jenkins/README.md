# Jenkins (VM1, opcional)

Jenkins **controlador** en un contenedor Docker de VM1, configurado 100 % por código (JCasC).
Usa el Docker de la VM (vía `docker.sock`) para construir imágenes y el kubeconfig de K3s para desplegar.

```
jenkins/
├── Dockerfile            # jenkins:lts + docker CLI + kubectl + plugins
├── plugins.txt
├── docker-compose.yml    # network_mode: host -> http://192.168.56.10:8080
├── .env.example          # JENKINS_ADMIN_PASSWORD
├── casc/jenkins.yaml     # usuario admin, nodo "backend-vm", jobs "frontend" y "backend"
└── pipelines/
    ├── Jenkinsfile.frontend   # corre en VM1 (built-in)
    └── Jenkinsfile.backend    # corre en el agente de VM2
```

## Levantar

```bash
cd ~/VM1/jenkins
cp -n .env.example .env          # cambia la contraseña si quieres
docker compose up -d --build     # la 1a vez tarda (descarga plugins)
docker compose logs -f           # espera "Jenkins is fully up and running"
```

Abre `http://192.168.56.10:8080` (admin / la contraseña del `.env`).

## Conectar el agente de VM2

En VM2: `~/VM2/jenkins/obtener-secreto.sh` y luego `docker compose up -d --build` (ver `VM2/jenkins/README.md`).
En *Manage Jenkins → Nodes* el nodo `backend-vm` debe pasar a **conectado**.

## Pipelines

| Job | Dónde corre | Etapas |
|---|---|---|
| `frontend` | VM1 (built-in) | Contexto → Build → Test → Push → Deploy |
| `backend` | VM2 (agente) | Contexto → Build → Test → Push → Deploy |

> Si al cambiar un Jenkinsfile no ves el cambio: *Manage Jenkins → Configuration as Code → Reload*.
> Si el job no se creó (error de Job DSL en los logs), crea un *Pipeline* a mano y pega el Jenkinsfile.

## RAM

Jenkins usa ~500–800 MB. Si VM1 tiene menos de 3 GB, apágalo cuando no lo uses: `docker compose stop`.
