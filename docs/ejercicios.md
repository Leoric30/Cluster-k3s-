# Ejercicios del laboratorio

Ejecuta los comandos `kubectl` en VM1 (o en VM2 después de `04-kubeconfig-desde-vm1.sh`).

## 1. Conocer los nodos
```bash
kubectl get nodes -o wide -L lab.cluster/rol
kubectl describe node backend-vm | sed -n '/Labels/,/Annotations/p;/Allocated/,/Events/p'
```
**Observa:** `ubuntuserver` tiene el rol `control-plane,master`; `backend-vm` aparece sin rol (`<none>`): es un worker.

## 2. ¿Dónde vive cada pod?
```bash
kubectl get pods -A -o wide --sort-by=.spec.nodeName
```
**Pregunta:** ¿en qué nodo están CoreDNS, Traefik, metrics-server? ¿Por qué el frontend nunca cae en VM2?

## 3. Seguir una petición de punta a punta
```bash
curl -s http://192.168.56.10/api/info | jq
kubectl -n kube-system logs deploy/traefik --tail=5        # Traefik la recibió
kubectl -n lab logs -l app=backend --tail=5 --prefix       # un pod backend la atendió
```
Abre la app y pulsa **Probar balanceo**: las 20 peticiones se reparten entre los 2 pods del backend.

## 4. Red entre nodos (flannel)
```bash
# En cada VM:
cat /run/flannel/subnet.env
ip -d link show flannel.1           # interfaz VXLAN
ip route | grep 10.42               # rutas hacia la subred de pods del otro nodo
# Desde un pod del frontend (VM1) llamar a un pod del backend (VM2):
kubectl -n lab exec deploy/frontend -- wget -qO- http://backend:8000/api/health
```

## 5. DNS interno
```bash
kubectl run -n lab dns --rm -it --image=busybox:1.36 --restart=Never -- \
  sh -c 'nslookup backend; nslookup postgres; cat /etc/resolv.conf'
```

## 6. Escalar
```bash
kubectl -n lab scale deploy/backend --replicas=4
kubectl -n lab get pods -l app=backend -o wide -w
```
Vuelve a **Probar balanceo** en el navegador. Regresa a 2 réplicas al terminar.

## 7. Autocuración (self-healing)
```bash
kubectl -n lab delete pod -l app=frontend --wait=false
kubectl -n lab get pods -w            # el Deployment crea pods nuevos al instante
```

## 8. Rolling update y rollback
```bash
# Cambia algo visible en VM1/frontend/html/index.html y:
~/VM1/scripts/05-build-push-frontend.sh v2 && ~/VM1/scripts/06-desplegar.sh v2
kubectl -n lab rollout history deploy/frontend
kubectl -n lab rollout undo deploy/frontend
```

## 9. Persistencia de PostgreSQL
```bash
# Crea notas en la app, luego mata la base:
kubectl -n lab delete pod postgres-0
kubectl -n lab get pods -w            # vuelve postgres-0 con el MISMO PVC → las notas siguen
sudo ls /var/lib/rancher/k3s/storage/ # (en VM2) aquí están los archivos de la BD
```
Mientras postgres reinicia, `/api/ready` da 503 y los pods backend salen del Service (READY 0/1).

## 10. NetworkPolicy
```bash
# Un pod "intruso" (sin app=backend) intenta conectarse a PostgreSQL → timeout
kubectl run -n lab intruso --rm -it --image=postgres:16-alpine --restart=Never -- \
  sh -c 'pg_isready -h postgres -t 5'
# Con la etiqueta app=backend sí entra
kubectl run -n lab amigo --rm -it --image=postgres:16-alpine --labels=app=backend --restart=Never -- \
  sh -c 'pg_isready -h postgres -t 5'
```
⚠️ El pod "amigo" tiene `app=backend`, así que el Service `backend` también le mandará tráfico mientras exista.

## 11. ¿Qué pasa si se cae VM2?
```bash
# Apaga VM2 desde VirtualBox (o: sudo systemctl stop k3s-agent en VM2)
kubectl get nodes -w                  # ~40 s después: backend-vm NotReady
kubectl -n lab get pods -o wide       # tras ~5 min los pods quedan Terminating/Pending
```
**Pregunta:** ¿por qué no se mueven a VM1? (pista: `nodeSelector` + el PVC `local-path` está atado al disco de VM2).
Enciende VM2 y observa cómo todo se recupera solo.

## 12. Mantenimiento: cordon y drain
```bash
kubectl cordon backend-vm             # no acepta pods nuevos
kubectl -n lab rollout restart deploy/backend
kubectl -n lab get pods -o wide       # los nuevos quedan Pending: ningún otro nodo cumple el nodeSelector
kubectl uncordon backend-vm
```

## 13. Recursos
```bash
kubectl top nodes
kubectl top pods -A --sort-by=memory
```

## 14. Jenkins (si lo activaste)
Lanza el job **backend** y observa en la consola `Nodo Jenkins: backend-vm`. Luego
`kubectl -n lab get deploy backend -o jsonpath='{.spec.template.spec.containers[0].image}'` → etiqueta `bN`.
