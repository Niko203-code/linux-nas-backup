#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${CONFIG_FILE:-$SCRIPT_DIR/backup.conf}"

if [[ ! -r "$CONFIG_FILE" ]]; then
  echo "Configuration not found: $CONFIG_FILE" >&2
  echo "Copy backup.conf.example to backup.conf and edit it first." >&2
  exit 1
fi
# Config is a trusted shell file owned by the user; keep it private.
source "$CONFIG_FILE"

: "${NAS_HOST:?Set NAS_HOST in backup.conf}"
: "${NAS_USER:?Set NAS_USER in backup.conf}"
: "${NAS_PATH:?Set NAS_PATH in backup.conf}"
: "${LOCAL_PATH:?Set LOCAL_PATH in backup.conf}"
DELETE_EXTRA="${DELETE_EXTRA:-no}"

command -v rsync >/dev/null || { echo "rsync is required" >&2; exit 1; }
[[ -d "$LOCAL_PATH" ]] || { echo "Local path does not exist: $LOCAL_PATH" >&2; exit 1; }
[[ "$DELETE_EXTRA" == yes || "$DELETE_EXTRA" == no ]] || { echo "DELETE_EXTRA must be yes or no" >&2; exit 1; }
[[ "$NAS_HOST" != *[[:space:]]* && "$NAS_USER" != *[[:space:]]* ]] || { echo "NAS host and username cannot contain whitespace" >&2; exit 1; }

DEST="${NAS_USER}@${NAS_HOST}:${NAS_PATH%/}/"
SOURCE="${LOCAL_PATH%/}/"
RSYNC_ARGS=(-av --itemize-changes --dry-run)
if [[ "$DELETE_EXTRA" == yes ]]; then
  RSYNC_ARGS+=(--delete)
  echo "Deletion is enabled; review the dry run carefully."
fi

echo "Dry run: $SOURCE -> $DEST"
rsync "${RSYNC_ARGS[@]}" -- "$SOURCE" "$DEST"
echo "Dry run complete. To perform the backup, remove --dry-run from RSYNC_ARGS after reviewing the output."
