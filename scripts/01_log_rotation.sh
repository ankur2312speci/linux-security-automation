#!/bin/bash

# Linux Security Automation Lab
# Script 01: Log Rotation and Cleanup

LOG_DIR="$HOME/linux-security-automation/logs"
MAX_SIZE_KB=1024          # rotate active logs bigger than 1 MB
COMPRESS_AFTER_DAYS=1     # gzip logs older than 1 day
DELETE_AFTER_DAYS=7       # delete .gz older than 7 days
STAMP=$(date +%F_%H%M%S)

echo "Starting log rotation..."
echo "Date: $(date)"

mkdir -p "$LOG_DIR"
echo "Log directory: $LOG_DIR"

# 1. Rotate oversized active logs (copy, then truncate)
find "$LOG_DIR" -maxdepth 1 -name '*.log' -size +${MAX_SIZE_KB}k -print0 |
while IFS= read -r -d '' f; do
  cp "$f" "$f.$STAMP" && : > "$f"
  echo "  rotated: $f"
done

# 2. Compress old logs
find "$LOG_DIR" -maxdepth 1 -type f \( -name '*.log' -o -name '*.log.*' \) \
  ! -name '*.gz' -mtime +$COMPRESS_AFTER_DAYS -print0 |
while IFS= read -r -d '' f; do
  gzip -f "$f" && echo "  compressed: $f"
done

# 3. Delete old compressed logs
find "$LOG_DIR" -maxdepth 1 -type f -name '*.gz' -mtime +$DELETE_AFTER_DAYS -print0 |
while IFS= read -r -d '' f; do
  rm -f "$f" && echo "  deleted: $f"
done

echo "Log rotation completed."
