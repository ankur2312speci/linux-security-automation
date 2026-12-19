# Linux Security Automation Lab

Cron-based Linux automation scripts for security and sysadmin tasks, written while learning SOC analyst skills (log analysis, persistence detection, integrity monitoring).

## Scripts

| # | Script | Purpose | Schedule |
|---|--------|---------|----------|
| 01 | scripts/01_log_rotation.sh | Rotate, compress and delete old logs | Daily 2:00 AM |
| 02 | scripts/02_failed_ssh_summary.sh | Summarize failed SSH logins, flag brute-force IPs | Daily 11:55 PM |
| 03 | scripts/03_cron_auditor.sh | Detect new or changed cron jobs (MITRE ATT&CK T1053.003) | Every 15 min |
| 04 | scripts/04_disk_alert.sh | Alert when a disk passes a usage threshold | Hourly |
| 05 | scripts/05_file_integrity.sh | Detect changes to important files using SHA-256 hashes | Every 30 min |

## Requirements
- Ubuntu/Debian (tested on WSL), bash, cron
- Script 02 needs read access to /var/log/auth.log (add your user to the adm group)

## Usage
Test each script manually before scheduling it:

    chmod +x scripts/*.sh
    ./scripts/01_log_rotation.sh

Cron entries are in `crontab/crontab.example` (uses $HOME for paths).

Scripts 03 and 05 create a baseline on first run. After a change you trust, run them with `--accept`.

## Disclaimer
Some scripts delete files or read system logs. Test on throwaway data first.
