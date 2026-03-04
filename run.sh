#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/.env}"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "File .env non trovato: $ENV_FILE" >&2
  exit 1
fi

set -a
source "$ENV_FILE"
set +a

: "${DOCKER_IMAGE:?Imposta DOCKER_IMAGE nel file .env}"
CONTAINER_NAME="${CONTAINER_NAME:-app-index}"
DOCKER_IMAGE_TAG="${DOCKER_IMAGE_TAG:-latest}"
HOST_PORT="${HOST_PORT:-6999}"
CONTAINER_PORT="${CONTAINER_PORT:-80}"

IMAGE_REF="${DOCKER_IMAGE}:${DOCKER_IMAGE_TAG}"

if docker ps -a --format '{{.Names}}' | grep -Fxq "$CONTAINER_NAME"; then
  docker rm -f "$CONTAINER_NAME" >/dev/null
fi

docker pull "$IMAGE_REF"

docker run -d \
  --name "$CONTAINER_NAME" \
  --restart unless-stopped \
  -p "${HOST_PORT}:${CONTAINER_PORT}" \
  "$IMAGE_REF"
