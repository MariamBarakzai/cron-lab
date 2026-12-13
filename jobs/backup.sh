#!/bin/bash
# backup.sh - sichert einen Ordner als tar.gz nach /root/bak, die letzten 6 bleiben
# Aufruf: ./backup.sh [QUELLORDNER]
export LC_ALL=C
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

QUELLE="${1:-/root/testdaten}"
ZIEL="/root/bak"
BEHALTEN=6
LOGDIR="/var/log/cron-lab"
LOG="$LOGDIR/backup.log"

mkdir -p "$ZIEL" "$LOGDIR"

if [ ! -d "$QUELLE" ]; then
    echo "$(date '+%F %T') FEHLER: $QUELLE nicht gefunden" >> "$LOG"
    exit 1
fi

NAME=$(basename "$QUELLE")
DATEI="$ZIEL/${NAME}_$(date +%Y-%m-%d_%H-%M-%S).tar.gz"

if tar -czf "$DATEI" -C "$(dirname "$QUELLE")" "$NAME" && tar -tzf "$DATEI" > /dev/null; then
    echo "$(date '+%F %T') OK: $DATEI ($(du -h "$DATEI" | cut -f1))" >> "$LOG"
else
    rm -f "$DATEI"
    echo "$(date '+%F %T') FEHLER: tar fehlgeschlagen" >> "$LOG"
    exit 1
fi

ls -1 "$ZIEL"/"${NAME}"_*.tar.gz | sort | head -n "-$BEHALTEN" | while read -r alt; do
    rm -f "$alt"
    echo "$(date '+%F %T') Alte Sicherung geloescht: $(basename "$alt")" >> "$LOG"
done