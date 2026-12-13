#!/bin/bash
# cron-monitor.sh - zeigt, ob Cron laeuft und ob die Jobs zuletzt gelaufen sind
# Aufruf: ./cron-monitor.sh [MAX_ALTER_TIMECHECK_STUNDEN] [MAX_ALTER_BACKUP_TAGE]
export LC_ALL=C

LOGDIR="${CRON_LAB_LOGDIR:-/var/log/cron-lab}"
MAX_TIME_H="${1:-26}"
MAX_BACKUP_D="${2:-32}"
fehler=0

echo "=== Cron-Monitor $(date '+%Y-%m-%d %H:%M:%S') ==="
echo

echo "--- Dienst ---"
if systemctl is-active --quiet cron 2>/dev/null; then
    echo "OK: cron laeuft"
else
    echo "FEHLER: cron laeuft nicht"
    fehler=$((fehler + 1))
fi
echo

echo "--- Eingetragene Jobs ---"
crontab -l 2>/dev/null | grep -v '^#' | grep -v '^$' || echo "Keine Jobs eingetragen"
echo

# pruefe NAME LOGDATEI MUSTER MAX_SEKUNDEN ERLAUBT_TEXT
pruefe() {
    local name="$1" datei="$2" muster="$3" max="$4"
    local zeile stempel ts jetzt alter

    if [ ! -f "$datei" ]; then
        echo "FEHLER: $name - Logdatei $datei fehlt"
        return 1
    fi
    zeile=$(grep -E "$muster" "$datei" | tail -n 1)
    if [ -z "$zeile" ]; then
        echo "FEHLER: $name - kein passender Eintrag im Log"
        return 1
    fi
    stempel="${zeile:0:19}"
    if ! ts=$(date -d "$stempel" +%s 2>/dev/null); then
        echo "FEHLER: $name - Zeitstempel '$stempel' nicht lesbar"
        return 1
    fi
    jetzt=$(date +%s)
    alter=$((jetzt - ts))
    if [ "$alter" -gt "$max" ]; then
        printf "FEHLER: %s - letzter Lauf %s (vor %dd %dh %dmin, erlaubt waeren %s)\n" \
            "$name" "$stempel" $((alter / 86400)) $((alter % 86400 / 3600)) $((alter % 3600 / 60)) "$5"
        return 1
    fi
    printf "OK: %s - letzter Lauf %s (vor %dd %dh %dmin)\n" \
        "$name" "$stempel" $((alter / 86400)) $((alter % 86400 / 3600)) $((alter % 3600 / 60))
}

echo "--- Letzte Laeufe ---"
pruefe "timecheck" "$LOGDIR/timecheck.log" '^[0-9]{4}-' $((MAX_TIME_H * 3600)) "${MAX_TIME_H}h" || fehler=$((fehler + 1))
pruefe "backup"    "$LOGDIR/backup.log"    ' OK:'       $((MAX_BACKUP_D * 86400)) "${MAX_BACKUP_D}d" || fehler=$((fehler + 1))

echo
if [ "$fehler" -eq 0 ]; then
    echo "ALLES OK"
else
    echo "$fehler Problem(e) gefunden"
    exit 1
fi