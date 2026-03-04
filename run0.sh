#!/usr/bin/env bash

set -euo pipefail

IMAGE_REF="docker.io/andpra70/app-index:latest"
CONTAINER_NAME="app-index"
HOST_PORT="6999"
CONTAINER_PORT="80"

if docker ps -a --format '{{.Names}}' | grep -Fxq "$CONTAINER_NAME"; then
  docker rm -f "$CONTAINER_NAME" >/dev/null
fi

docker pull "$IMAGE_REF"

docker run -d \
  --name "$CONTAINER_NAME" \
  --restart unless-stopped \
  -p "${HOST_PORT}:${CONTAINER_PORT}" \
  "$IMAGE_REF"
