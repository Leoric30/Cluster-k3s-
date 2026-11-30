# Jenkins agente (VM2, opcional)

Jenkins sigue el modelo **controlador / agentes**: el controlador (VM1) agenda los jobs y el agente (aquí)
los ejecuta. El job `backend` tiene `agent { label 'backend-vm' }`, así que se construye en VM2, donde
está el código del backend.

```
VM1 Jenkins :8080  ◄──── WebSocket ────  VM2 jenkins-agent (contenedor)
                                              ├─ docker.sock  → build/push de la imagen
                                              └─ ~/.kube/config → kubectl apply
```

## Pasos

```bash
# 0) Jenkins de VM1 arriba y ~/.kube/config creado (scripts/04-kubeconfig-desde-vm1.sh)
cd ~/VM2/jenkins
./obtener-secreto.sh                  # pide la contraseña de admin
docker compose up -d --build
docker compose logs -f                # debe decir "Connected"
```

Luego en `http://192.168.56.10:8080` → job **backend** → *Build Now*.

El Jenkinsfile está en `VM1/jenkins/pipelines/Jenkinsfile.backend` (lo lee el controlador).
