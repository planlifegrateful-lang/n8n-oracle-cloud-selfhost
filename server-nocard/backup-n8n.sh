#!/bin/sh
# PLG n8n backup (Mac/Linux) — backs up the n8n data volume to ./backups/
# Run: sh backup-n8n.sh   (requires Docker running and n8n started at least once)
set -e
cd "$(dirname "$0")"
mkdir -p backups
STAMP=$(date +%Y-%m-%d-%H%M)
echo "Backing up n8n data volume to backups/n8n-backup-$STAMP.tar.gz ..."
docker run --rm -v plg_n8n_data:/data -v "$PWD/backups":/backup alpine tar czf "/backup/n8n-backup-$STAMP.tar.gz" -C /data .
echo "Backup saved: backups/n8n-backup-$STAMP.tar.gz"
echo "Keep a copy of the newest backup somewhere off this computer."
