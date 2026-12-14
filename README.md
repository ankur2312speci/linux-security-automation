# Linux Security Automation Lab

Cron-based Linux automation scripts for security and sysadmin tasks.

| # | Script | Purpose | Schedule |
|---|--------|---------|----------|
| 01 | scripts/01_log_rotation.sh | Rotate, compress and delete old logs | Daily 2:00 AM |

## Usage
    chmod +x scripts/01_log_rotation.sh
    ./scripts/01_log_rotation.sh
Cron examples are in `crontab/crontab.example`.

## Disclaimer
Some scripts delete files. Test on throwaway data first.
