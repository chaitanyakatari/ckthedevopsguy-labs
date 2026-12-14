#!/bin/bash
set -euo pipefail
if [ $# -eq 0 ]; then
  echo "Usage: $0 file..."
  exit 1
fi
for f in "$@"; do
  cp "$f" backups/
done
echo "Backup done!"
