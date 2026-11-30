# Frontend estático servido por Nginx. Corre en VM1 (ubuntuserver).
FROM nginx:1.27-alpine

# Valores por defecto si se ejecuta fuera de Kubernetes (docker run)
ENV POD_NAME=docker-local \
    NODE_NAME=sin-kubernetes \
    POD_IP=127.0.0.1 \
    APP_VERSION=dev

# La imagen oficial de Nginx procesa /etc/nginx/templates/*.template con envsubst al arrancar
COPY nginx/default.conf.template /etc/nginx/templates/default.conf.template
COPY html/ /usr/share/nginx/html/

EXPOSE 80
