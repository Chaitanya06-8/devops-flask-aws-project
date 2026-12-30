#!/usr/bin/env bash
# Shared settings, loaded by the other scripts with "source".

CONTAINER_NAME="flask-app"
IMAGE_NAME="devops-flask-app:1.0"
HOST_PORT=5000
APP_DIR="$HOME/devops-flask-app"
DATA_DIR="$APP_DIR/appdata"
S3_BUCKET="${S3_BUCKET:-devops-flask-backup-chaitanya-737833}"
S3_PREFIX="backups"
BACKUP_TMP="/tmp"

# Prints a message with a timestamp
log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}
