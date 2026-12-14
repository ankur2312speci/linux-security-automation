#!/bin/bash

#Linux Security Automation Lab
#Script 02: Failed SSH Login Summary

#Script 02: Failed SSH Login Summary

#Tested on a fake log: it found 11 failures for today, ignored the successful login and the old December 1 entry, and flagged the one IP with 5 or more attempts.Tested on a fake log: it found 11 failures for today, ignored the successful login and the old December 1 entry, and flagged the one IP with 5 or more attempts.
# Usage: ./02_failed_ssh_summary.sh [logfile]	

LOG_FILE="${1:-/var/log/auth.log}"
REPORT_DIR="$HOME/linux-security-automation/reports"
THRESHOLD=5
TODAY_ISO=$(date +%F)
TODAY_OLD=$(date '+b %e')
REPORT="$REPORT_DIR/ssh_failed_$TODAY_ISO.txt"

mkdir -p "$REPORT_DIR"

if [ ! -r "$LOG_FILE" ]; then
  echo "Cannot read $LOG_FILE (missing, or you need sudo / adm group)"
  exit 1
fi

# Step 1: today's failed password lines only
FAILED=$(grep -E "^($TODAY_ISO|$TODAY_OLD)" "$LOG_FILE" | grep "Failed password")

if [ -z "$FAILED" ]; then
  echo "No failed SSH logins found for $TODAY_ISO" | tee "$REPORT"
  exit 0
fi
#step 2: build the report
{
  echo "SSH Failed Login Report - $TODAY_ISO"
  echo "Log file: $LOG_FILE"
  echo "======================================"
  echo "Total failed attempts: $(echo "$FAILED" | wc -l)"
  echo
  echo "Top 10 source IPs:"
  echo "$FAILED" | awk '{for(i=1;i<=NF;i++) if($i=="from") print $(i+1)}' \
    | sort | uniq -c | sort -rn | head -10
  echo
  echo "Top 10 usernames targeted:"
  echo "$FAILED" | awk '{for(i=1;i<=NF;i++) if($i=="for"){ if($(i+1)=="invalid") print $(i+3); else print $(i+1); break }}' \
    | sort | uniq -c | sort -rn | head -10
  echo
  echo "IPs with $THRESHOLD or more failures (possible brute force):"
  echo "$FAILED" | awk '{for(i=1;i<=NF;i++) if($i=="from") print $(i+1)}' \
    | sort | uniq -c | awk -v t="$THRESHOLD" '$1>=t {print "  ALERT: " $2 " (" $1 " attempts)"}'
} | tee "$REPORT"

echo
echo "Report saved: $REPORT"

