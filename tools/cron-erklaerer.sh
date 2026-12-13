#!/bin/bash
# cron-erklaerer.sh - uebersetzt einen Cron-Ausdruck in Worte
# Aufruf: ./cron-erklaerer.sh "0 3 * * *"
export LC_ALL=C

AUSDRUCK="${1:-}"
if [ -z "$AUSDRUCK" ]; then
    echo "Aufruf: $0 \"MINUTE STUNDE TAG MONAT WOCHENTAG\""
    exit 2
fi

# Kurzschreibweisen
case "$AUSDRUCK" in
    @yearly|@annually) AUSDRUCK="0 0 1 1 *" ;;
    @monthly)          AUSDRUCK="0 0 1 * *" ;;
    @weekly)           AUSDRUCK="0 0 * * 0" ;;
    @daily|@midnight)  AUSDRUCK="0 0 * * *" ;;
    @hourly)           AUSDRUCK="0 * * * *" ;;
esac

read -r MIN STD TAG MON WTAG REST <<< "$AUSDRUCK"
if [ -z "$WTAG" ] || [ -n "$REST" ]; then
    echo "FEHLER: Ein Cron-Ausdruck hat genau 5 Felder"
    exit 2
fi

MONATE=("" Januar Februar Maerz April Mai Juni Juli August September Oktober November Dezember)
TAGE=(Sonntag Montag Dienstag Mittwoch Donnerstag Freitag Samstag Sonntag)

# Text fuer eine einzelne Zahl
name() {
    case "$1" in
        min)  echo "Minute $2" ;;
        std)  echo "Stunde $2" ;;
        tag)  echo "Tag $2" ;;
        mon)  echo "${MONATE[$2]}" ;;
        wtag) echo "${TAGE[$2]}" ;;
    esac
}

# beschreibe ART WERT MIN MAX EINHEIT JEDES
beschreibe() {
    local art="$1" wert="$2" lo="$3" hi="$4" einheit="$5" jedes="$6"
    local teile=() t n schritt von bis o ergebnis=""
    local out=()
    local re_schritt='^\*/([0-9]+)$'
    local re_bereich='^([0-9]+)-([0-9]+)$'
    local re_zahl='^[0-9]+$'

    if [ "$wert" = "*" ]; then
        echo "$jedes"
        return 0
    fi

    IFS=',' read -ra teile <<< "$wert"
    for t in "${teile[@]}"; do
        if [[ "$t" =~ $re_schritt ]]; then
            schritt=$((10#${BASH_REMATCH[1]}))
            if [ "$schritt" -lt 1 ] || [ "$schritt" -gt "$hi" ]; then return 1; fi
            out+=("alle $schritt $einheit")
        elif [[ "$t" =~ $re_bereich ]]; then
            von=$((10#${BASH_REMATCH[1]}))
            bis=$((10#${BASH_REMATCH[2]}))
            if [ "$von" -lt "$lo" ] || [ "$bis" -gt "$hi" ] || [ "$von" -gt "$bis" ]; then return 1; fi
            out+=("von $(name "$art" "$von") bis $(name "$art" "$bis")")
        elif [[ "$t" =~ $re_zahl ]]; then
            n=$((10#$t))
            if [ "$n" -lt "$lo" ] || [ "$n" -gt "$hi" ]; then return 1; fi
            out+=("$(name "$art" "$n")")
        else
            return 1
        fi
    done

    for o in "${out[@]}"; do
        ergebnis+="${ergebnis:+, }$o"
    done
    echo "$ergebnis"
}

fehler() {
    echo "FEHLER: $1"
    exit 2
}

T_MIN=$(beschreibe min  "$MIN"  0 59 "Minuten" "jede Minute")          || fehler "Minute '$MIN' ist ungueltig (erlaubt: 0-59)"
T_STD=$(beschreibe std  "$STD"  0 23 "Stunden" "jede Stunde")          || fehler "Stunde '$STD' ist ungueltig (erlaubt: 0-23)"
T_TAG=$(beschreibe tag  "$TAG"  1 31 "Tage"    "jeder Tag des Monats") || fehler "Tag '$TAG' ist ungueltig (erlaubt: 1-31)"
T_MON=$(beschreibe mon  "$MON"  1 12 "Monate"  "jeder Monat")          || fehler "Monat '$MON' ist ungueltig (erlaubt: 1-12)"
T_WTG=$(beschreibe wtag "$WTAG" 0 7  "Tage"    "jeder Wochentag")      || fehler "Wochentag '$WTAG' ist ungueltig (erlaubt: 0-7)"

echo "Ausdruck: $MIN $STD $TAG $MON $WTAG"
echo
printf "%-10s %-8s %s\n" "Feld" "Wert" "Bedeutung"
printf "%-10s %-8s %s\n" "Minute"    "$MIN"  "$T_MIN"
printf "%-10s %-8s %s\n" "Stunde"    "$STD"  "$T_STD"
printf "%-10s %-8s %s\n" "Tag"       "$TAG"  "$T_TAG"
printf "%-10s %-8s %s\n" "Monat"     "$MON"  "$T_MON"
printf "%-10s %-8s %s\n" "Wochentag" "$WTAG" "$T_WTG"
echo

# Zusammenfassung in einem Satz
re_zahl='^[0-9]+$'
re_schritt='^\*/([0-9]+)$'

if [[ "$MIN" =~ $re_zahl ]] && [[ "$STD" =~ $re_zahl ]]; then
    zeit=$(printf "um %02d:%02d Uhr" $((10#$STD)) $((10#$MIN)))
elif [[ "$MIN" =~ $re_schritt ]] && [ "$STD" = "*" ]; then
    zeit="alle $((10#${BASH_REMATCH[1]})) Minuten"
elif [ "$MIN" = "*" ] && [ "$STD" = "*" ]; then
    zeit="jede Minute"
elif [[ "$MIN" =~ $re_zahl ]] && [ "$STD" = "*" ]; then
    zeit="jede Stunde zur Minute $((10#$MIN))"
else
    zeit="zu den Zeiten laut Tabelle"
fi

if [ "$TAG" = "*" ] && [ "$MON" = "*" ] && [ "$WTAG" = "*" ]; then
    tage="jeden Tag"
elif [[ "$TAG" =~ $re_zahl ]] && [ "$MON" = "*" ] && [ "$WTAG" = "*" ]; then
    tage="am $((10#$TAG)). jedes Monats"
elif [ "$TAG" = "*" ] && [ "$MON" = "*" ] && [[ "$WTAG" =~ $re_zahl ]]; then
    tage="jeden $(name wtag $((10#$WTAG)))"
elif [[ "$TAG" =~ $re_zahl ]] && [[ "$MON" =~ $re_zahl ]] && [ "$WTAG" = "*" ]; then
    tage="am $((10#$TAG)). $(name mon $((10#$MON)))"
else
    tage="an den Tagen laut Tabelle"
fi

echo "Zusammengefasst: $zeit, $tage"

if [ "$TAG" != "*" ] && [ "$WTAG" != "*" ]; then
    echo
    echo "Achtung: Sind Tag und Wochentag beide gesetzt, laeuft der Job,"
    echo "wenn EINES von beiden passt (ODER, nicht UND)."
fi