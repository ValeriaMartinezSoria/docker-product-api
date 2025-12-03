#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"          # ejemplo: usuario/repo:latest
CONTAINER_NAME="mvp-apache"
PORT=80

echo "Desplegando imagen: $IMAGE"

# instalar docker si no existe (simple check para Ubuntu/Debian)
if ! command -v docker >/dev/null 2>&1; then
  echo "Docker no encontrado. Intentando instalar (Debian/Ubuntu)..."
  if [ -f /etc/debian_version ]; then
    sudo apt-get update -y
    sudo apt-get install -y docker.io
    sudo systemctl enable --now docker
  else
    echo "Instalación automática de Docker no soportada en esta distro. Abortando."
    exit 1
  fi
fi

# eliminar contenedor previo si existe
if docker ps -a --format '{{.Names}}' | grep -Eq "^${CONTAINER_NAME}\$"; then
  echo "Eliminando contenedor viejo..."
  docker rm -f "${CONTAINER_NAME}" || true
fi

echo "Haciendo docker pull ${IMAGE}"
docker pull "${IMAGE}"

echo "Ejecutando contenedor..."
docker run -d --name "${CONTAINER_NAME}" -p ${PORT}:80 --restart unless-stopped "${IMAGE}"

echo "Listo. Contenedor en ejecución:"
docker ps --filter "name=${CONTAINER_NAME}" --format "table {{.ID}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
