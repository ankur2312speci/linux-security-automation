#!/bin/bash

# Linux Security Automation Lab
# Script 04: Disk Usage Alert
# Usage: ./04_disk_alert.sh [threshold_percent]   (default 80)

THRESHOLD="${1:-80}"
LOG_FILE="$HOME/linux-security-automation/logs/disk_alert.log"

mkdir -p "$(dirname "$LOG_FILE")"

echo "Disk usage check - $(date '+%F %T') (alert at ${THRESHOLD}%)"

# df lists every disk; we skip temporary/virtual ones and read "percent mountpoint"
df -hP -x tmpfs -x devtmpfs -x squashfs -x overlay | awk 'NR>1 {print $5, $6}' | while read -r pct mount; do
  usage=${pct%\%}                      # "85%" becomes "85"
  if [ "$usage" -ge "$THRESHOLD" ]; then
    echo "[$(date "+%F %T")] ALERT: $mount is ${usage}% full" | tee -a "$LOG_FILE"
  else
    echo "OK:    $mount (${usage}%)"
  fi
done
