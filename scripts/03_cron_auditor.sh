#!/bin/bash

# Linux Security Automation Lab
# Script 03: Cron Job Auditor (persistence check, MITRE ATT&CK T1053.003)
# Usage: ./03_cron_auditor.sh            check for changes
#        ./03_cron_auditor.sh --accept   accept current state as the new baseline

BASE_DIR="$HOME/linux-security-automation/baselines"
BASELINE="$BASE_DIR/cron_baseline.txt"
CURRENT="$BASE_DIR/cron_current.txt"
SUSPICIOUS='curl|wget|nc |ncat|/tmp/|/dev/shm|base64|/dev/tcp|bash -i|python -c'

mkdir -p "$BASE_DIR"

# Step 1: collect every cron job we can see (comments and blank lines removed)
{
  echo "== user crontab ($USER)"
  crontab -l 2>/dev/null
  echo "== /etc/crontab"
  cat /etc/crontab 2>/dev/null
  for f in /etc/cron.d/*; do
    [ -f "$f" ] && { echo "== $f"; cat "$f"; }
  done
  echo "== scripts in cron.hourly/daily/weekly/monthly"
  ls -1 /etc/cron.hourly /etc/cron.daily /etc/cron.weekly /etc/cron.monthly 2>/dev/null
} | grep -vE '^\s*(#|$)' > "$CURRENT"

# Step 2: accept mode
if [ "$1" == "--accept" ]; then
  cp "$CURRENT" "$BASELINE"
  echo "Baseline updated."
  exit 0
fi

# Step 3: first run creates the baseline
if [ ! -f "$BASELINE" ]; then
  cp "$CURRENT" "$BASELINE"
  echo "First run: baseline saved to $BASELINE"
  exit 0
fi

# Step 4: compare with baseline
echo "Cron audit - $(date)"
if diff -q "$BASELINE" "$CURRENT" > /dev/null; then
  echo "OK: no cron changes."
else
  echo "ALERT: cron configuration changed!"
  diff -u "$BASELINE" "$CURRENT"
fi

# Step 5: look for suspicious keywords in current jobs
HITS=$(grep -E "$SUSPICIOUS" "$CURRENT")
if [ -n "$HITS" ]; then
  echo
  echo "WARNING: suspicious keywords in cron jobs:"
  echo "$HITS"
fi
