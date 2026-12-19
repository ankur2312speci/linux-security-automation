#!/bin/bash

# Linux Security Automation Lab
# Script 05: File Integrity Checker (hash baseline comparison)
# Usage: ./05_file_integrity.sh            check files against the baseline
#        ./05_file_integrity.sh --accept   rebuild the baseline (after a change you trust)

BASE_DIR="$HOME/linux-security-automation/baselines"
BASELINE="$BASE_DIR/integrity_baseline.txt"
LOG_FILE="$HOME/linux-security-automation/logs/integrity.log"

# Important files to watch (add your own)
WATCH_FILES=(
  /etc/passwd
  /etc/group
  /etc/hosts
  /etc/ssh/sshd_config
  /etc/crontab
  "$HOME/.bashrc"
  "$HOME/.ssh/authorized_keys"
)

mkdir -p "$BASE_DIR" "$(dirname "$LOG_FILE")"

build_baseline() {
  for f in "${WATCH_FILES[@]}"; do
    [ -r "$f" ] && sha256sum "$f"      # skip files that don't exist or can't be read
  done > "$BASELINE"
}

# Rebuild mode
if [ "$1" == "--accept" ]; then
  build_baseline
  echo "Baseline rebuilt: $(wc -l < "$BASELINE") files recorded."
  exit 0
fi

# First run
if [ ! -f "$BASELINE" ]; then
  build_baseline
  echo "First run: baseline saved ($(wc -l < "$BASELINE") files recorded)."
  exit 0
fi

# Check: sha256sum -c re-hashes every file and compares with the saved hash
echo "Integrity check - $(date '+%F %T')"
PROBLEMS=$(sha256sum -c "$BASELINE" 2>&1 | grep -v ': OK$' | grep -v 'WARNING')

if [ -z "$PROBLEMS" ]; then
  echo "OK: all $(wc -l < "$BASELINE") watched files unchanged."
else
  echo "ALERT: integrity problem detected!"
  echo "$PROBLEMS"
  echo "[$(date '+%F %T')] ALERT: $PROBLEMS" | tr '\n' ' ' >> "$LOG_FILE"
  echo >> "$LOG_FILE"
  exit 1
fi
