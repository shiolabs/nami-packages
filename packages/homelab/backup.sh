#!/usr/bin/env bash
# homelab-backup: backs up every listed service's data folder
# (/var/lib/homelab/backup-paths) with restic, to the repository in
# /etc/homelab/backup.env, then keeps 7 daily, 4 weekly and 12 monthly
# snapshots. Run by homelab-backup.service (root), daily.
set -euo pipefail
set -a; . /etc/homelab/backup.env; set +a
: "${RESTIC_REPOSITORY:?set RESTIC_REPOSITORY in /etc/homelab/backup.env}"
if [ -z "${RESTIC_PASSWORD:-}${RESTIC_PASSWORD_FILE:-}" ]; then
  # A password of its own, made once: without it nobody can read the backups. Keep a copy.
  [ -s /var/lib/homelab/restic-password ] || (umask 077; head -c 24 /dev/urandom | base64 > /var/lib/homelab/restic-password)
  export RESTIC_PASSWORD_FILE=/var/lib/homelab/restic-password
fi
export RESTIC_CACHE_DIR=/var/cache/homelab-backup
# Folders a dynamic user's service keeps are links into /var/lib/private: the real ones.
mapfile -t paths < <(while read -r p; do [ -e "$p" ] && readlink -f "$p"; done < /var/lib/homelab/backup-paths | sort -u)
[ ${#paths[@]} -gt 0 ] || { echo "homelab: nothing to back up"; exit 0; }
restic cat config >/dev/null 2>&1 || restic init
restic backup --tag homelab --exclude-caches "${paths[@]}"
restic forget --tag homelab --keep-daily 7 --keep-weekly 4 --keep-monthly 12 --prune
