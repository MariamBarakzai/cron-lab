#!/bin/bash
# timecheck.sh - schreibt Datum, Uhrzeit und Laufzeit in eine Logdatei
export LC_ALL=C
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

LOGDIR="/var/log/cron-lab"
mkdir -p "$LOGDIR"

echo "$(date '+%Y-%m-%d %H:%M:%S %Z') | $(hostname) | $(uptime -p)" >> "$LOGDIR/timecheck.log"