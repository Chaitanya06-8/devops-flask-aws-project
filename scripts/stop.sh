#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/config.sh"

if [ "$(docker ps -q -f name="^${CONTAINER_NAME}$")" ]; then
  log "Stopping container '$CONTAINER_NAME'..."
  docker stop "$CONTAINER_NAME"
  log "Stopped."
else
  log "Container '$CONTAINER_NAME' is not running."
fi
