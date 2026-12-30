#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/config.sh"

if [ "$(docker ps -q -f name="^${CONTAINER_NAME}$")" ]; then
  log "Container '$CONTAINER_NAME' is already running."
  exit 0
fi

if [ "$(docker ps -aq -f name="^${CONTAINER_NAME}$")" ]; then
  log "Starting existing container '$CONTAINER_NAME'..."
  docker start "$CONTAINER_NAME"
else
  log "Creating and starting container '$CONTAINER_NAME'..."
  mkdir -p "$DATA_DIR"
  docker run -d \
    --name "$CONTAINER_NAME" \
    -p "${HOST_PORT}:5000" \
    -v "${DATA_DIR}:/app/data" \
    --restart unless-stopped \
    "$IMAGE_NAME"
fi

log "Done. Check with: ./status.sh"
