#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/backup.conf"

read -rp "NAS hostname or IP: " NAS_HOST
read -rp "NAS username: " NAS_USER
read -rp "NAS destination path [/volume1/backups]: " NAS_PATH
NAS_PATH=${NAS_PATH:-/volume1/backups}
read -rp "Local directory to back up [$HOME/Documents]: " LOCAL_PATH
LOCAL_PATH=${LOCAL_PATH:-$HOME/Documents}

[[ -n "$NAS_HOST" && "$NAS_HOST" != *[[:space:]]* ]] || { echo "Enter a valid NAS hostname or IP." >&2; exit 1; }
[[ -n "$NAS_USER" && "$NAS_USER" != *[[:space:]]* ]] || { echo "Enter a valid NAS username." >&2; exit 1; }
[[ -d "$LOCAL_PATH" ]] || { echo "Local directory does not exist: $LOCAL_PATH" >&2; exit 1; }

# Bash %q safely encodes user-entered values for a shell configuration file.
{
  printf 'NAS_HOST=%q\n' "$NAS_HOST"
  printf 'NAS_USER=%q\n' "$NAS_USER"
  printf 'NAS_PATH=%q\n' "$NAS_PATH"
  printf 'LOCAL_PATH=%q\n' "$LOCAL_PATH"
  printf "DELETE_EXTRA='no'\n"
} > "$CONFIG_FILE"
chmod 600 "$CONFIG_FILE"

printf '\nConfiguration saved to %s\n' "$CONFIG_FILE"
printf 'Run ./git-backup.sh to preview the changes. It performs a dry run by default.\n'
printf 'Review output before editing DELETE_EXTRA or removing --dry-run.\n'
