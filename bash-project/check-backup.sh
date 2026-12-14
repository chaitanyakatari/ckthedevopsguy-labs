#!/bin/bash
set -euo pipefail
if [ $# -eq 0 ]; then
  echo "Usage: $0 URL"
  exit 1
fi
url=$1
cd "$HOME/scripts"
mkdir -p backups
logfile=check-backup.log
log() {
  echo "$(date '+%F %T') $1" | tee -a "$logfile"
}
if curl -fsS "$url" > /dev/null; then
  log "OK: $url is up"
else
  log "FAIL: $url is down"
  exit 1
fi
file="backups/site-$(date +%F-%H%M).tar.gz"
tar -czf "$file" site
log "Backup saved: $file"
