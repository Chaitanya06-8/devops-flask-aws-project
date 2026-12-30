#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/config.sh"

LINES="${1:-50}"
log "Last $LINES log lines for '$CONTAINER_NAME':"
docker logs --tail "$LINES" "$CONTAINER_NAME"
