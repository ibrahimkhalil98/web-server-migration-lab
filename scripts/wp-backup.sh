#!/bin/bash
# WordPress backup: database + files, keeps the last 7 days,
# then copies everything to a second server with rsync over SSH.
# Run daily from root's crontab, e.g.:  0 2 * * * /usr/local/bin/wp-backup.sh
set -e

# --- Settings: change these for your own setup ---
DB_NAME="wordpress"
SITE_DIR="/var/www"
SITE_FOLDER="wordpress"
DEST="/backup"
REMOTE="backupuser@backup-server:~/web01-backups/"
KEEP_DAYS=7
LOG="/var/log/wp-backup.log"
# --------------------------------------------------

DATE=$(date +%F_%H%M)

mysqldump "$DB_NAME" > "$DEST/wordpress-db-$DATE.sql"
tar -czf "$DEST/wordpress-files-$DATE.tar.gz" -C "$SITE_DIR" "$SITE_FOLDER"
find "$DEST" -type f -mtime +"$KEEP_DAYS" -delete
rsync -az --delete "$DEST/" "$REMOTE" >> "$LOG" 2>&1
echo "$(date '+%F %T') backup OK: $DATE" >> "$LOG"
