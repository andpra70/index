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
DOCKERFILE_PATH="${DOCKERFILE_PATH:-Dockerfile}"
BUILD_CONTEXT="${BUILD_CONTEXT:-.}"
DOCKER_IMAGE_TAG="${DOCKER_IMAGE_TAG:-latest}"

IMAGE_REF="${DOCKER_IMAGE}:${DOCKER_IMAGE_TAG}"

cd "$ROOT_DIR"

docker build \
  -f "$DOCKERFILE_PATH" \
  -t "$IMAGE_REF" \
  "$BUILD_CONTEXT"

docker push "$IMAGE_REF"
