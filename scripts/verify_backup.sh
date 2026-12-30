#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/config.sh"

LAST_FILE="${BACKUP_TMP}/last_backup.txt"

if [ ! -f "$LAST_FILE" ]; then
  log "ERROR: no record of a previous backup ($LAST_FILE missing)."
  exit 1
fi

ARCHIVE_NAME="$(cat "$LAST_FILE")"
S3_URI="s3://${S3_BUCKET}/${S3_PREFIX}/${ARCHIVE_NAME}"

log "Checking that $S3_URI exists..."
if aws s3 ls "$S3_URI" > /dev/null 2>&1; then
  log "VERIFIED: backup exists in S3."
  aws s3 ls "$S3_URI"
else
  log "FAILED: backup NOT found in S3."
  exit 1
fi
