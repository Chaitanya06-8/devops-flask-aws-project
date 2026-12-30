#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/config.sh"

TIMESTAMP="$(date '+%Y%m%d-%H%M%S')"
ARCHIVE_NAME="appdata-${TIMESTAMP}.tar.gz"
ARCHIVE_PATH="${BACKUP_TMP}/${ARCHIVE_NAME}"
S3_URI="s3://${S3_BUCKET}/${S3_PREFIX}/${ARCHIVE_NAME}"

if [ ! -d "$DATA_DIR" ]; then
  log "ERROR: data directory $DATA_DIR not found."
  exit 1
fi

log "Creating archive $ARCHIVE_PATH ..."
tar -czf "$ARCHIVE_PATH" -C "$DATA_DIR" .

log "Uploading to $S3_URI ..."
if aws s3 cp "$ARCHIVE_PATH" "$S3_URI" --only-show-errors; then
  log "Backup uploaded successfully: $ARCHIVE_NAME"
  echo "$ARCHIVE_NAME" > "${BACKUP_TMP}/last_backup.txt"
else
  log "ERROR: upload to S3 failed."
  rm -f "$ARCHIVE_PATH"
  exit 1
fi

rm -f "$ARCHIVE_PATH"
