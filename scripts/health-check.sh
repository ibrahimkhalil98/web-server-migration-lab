#!/bin/bash
# Health check for a WordPress server: services, website, disk.
# Restarts any stopped service and logs a warning.
# Run every 5 minutes from root's crontab, e.g.:  */5 * * * * /usr/local/bin/health-check.sh

# --- Settings: change these for your own setup ---
SERVICES="nginx mariadb php8.5-fpm"
SITE_URL="http://localhost/"
DISK_LIMIT=80
LOG="/var/log/health-check.log"
# --------------------------------------------------

NOW=$(date '+%F %T')
STATUS=OK

for SVC in $SERVICES; do
  if ! systemctl is-active --quiet "$SVC"; then
    echo "$NOW WARNING: $SVC is down, restarting" >> "$LOG"
    systemctl restart "$SVC"
    STATUS=WARN
  fi
done

CODE=$(curl -s -o /dev/null -w "%{http_code}" "$SITE_URL")
if [ "$CODE" != "200" ] && [ "$CODE" != "301" ] && [ "$CODE" != "302" ]; then
  echo "$NOW WARNING: website returned HTTP $CODE" >> "$LOG"
  STATUS=WARN
fi

DISK=$(df / --output=pcent | tail -1 | tr -dc '0-9')
if [ "$DISK" -ge "$DISK_LIMIT" ]; then
  echo "$NOW WARNING: disk usage at ${DISK}%" >> "$LOG"
  STATUS=WARN
fi

echo "$NOW check $STATUS (disk ${DISK}%, http $CODE)" >> "$LOG"
