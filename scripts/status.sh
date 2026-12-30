#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/config.sh"

log "Container status:"
docker ps -a --filter "name=^${CONTAINER_NAME}$" \
  --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

for attempt in 1 2 3 4 5; do
  if curl -fsS --max-time 5 "http://localhost:${HOST_PORT}/health" > /dev/null 2>&1; then
    log "Health check: OK"
    exit 0
  fi
  log "Health check attempt $attempt/5 failed, retrying in 2s..."
  sleep 2
done

log "Health check: FAILED"
exit 1
