# Cron Lab

Ein Lernprojekt zu **Cron** auf Debian. Zwei Skripte laufen automatisch (ein Zeitcheck jeden Tag, ein Backup jeden Monat), dazu gibt es einen Erklärer für Cron-Ausdrücke und einen Monitor, der prüft, ob die Jobs wirklich gelaufen sind.

| Ordner | Skript | Aufgabe |
|---|---|---|
| `jobs/` | `timecheck.sh` | Schreibt Datum, Uhrzeit und Laufzeit des Servers in eine Logdatei |
| `jobs/` | `backup.sh` | Sichert einen Ordner als `tar.gz` nach `/root/bak`, die letzten 6 bleiben |
| `tools/` | `cron-erklaerer.sh` | Übersetzt einen Cron-Ausdruck in Worte und prüft ihn auf Fehler |
| `tools/` | `cron-monitor.sh` | Prüft den Cron-Dienst und das Alter des letzten Laufs jedes Jobs |

## Die Jobs in der crontab

```
AUSGABE_EINFUEGEN
```
- `0 3 * * *`: täglich um 03:00 Uhr
- `0 2 1 * *`: am 1. jedes Monats um 02:00 Uhr

## Beispiel: Log eines Jobs

```
AUSGABE_EINFUEGEN
```

## Erklärer

```
./cron-erklaerer.sh "0 2 1 * *"
```
```
AUSGABE_EINFUEGEN
```
Er erkennt auch falsche Ausdrücke:
```
./cron-erklaerer.sh "0 25 * * *"
FEHLER: Stunde '25' ist ungueltig (erlaubt: 0-23)
```

## Monitor

```
./cron-monitor.sh
```
```
AUSGABE_EINFUEGEN
```
Der Monitor beendet sich mit Exit-Code 1, wenn ein Job zu lange nicht gelaufen ist oder Cron nicht läuft. Die erlaubten Alter lassen sich angeben: `./cron-monitor.sh 26 32` (Stunden für den Zeitcheck, Tage für das Backup).

## Entscheidungen

| Entscheidung | Warum |
|---|---|
| Die Skripte setzen ihren `PATH` selbst | Cron startet mit einer kleinen Umgebung. |
| Absolute Pfade in der crontab | Cron startet nicht im Ordner des Skripts. |
| Ausgabe in Logdateien unter `/var/log/cron-lab` | Cron hat keinen Bildschirm, und es gibt keinen automatischen Neuversuch. |
| Backup wird nach dem Packen geprüft | Eine beschädigte Datei wird gelöscht und nicht als Backup behalten. |
| Der Monitor prüft das **Alter** des letzten Laufs | Ein Job, der still nicht mehr läuft, fällt sonst nicht auf. |
| Der Erklärer weist auf die ODER-Regel hin | Sind Tag und Wochentag gesetzt, reicht einer von beiden. |

## Einrichtung

Auf einem Debian-Server als `root`:
```
apt-get install -y git cron
git clone https://github.com/MariamBarakzai/cron-lab.git
mkdir -p /root/testdaten
crontab -e
```
In der crontab ergänzen:
```
0 3 * * * /root/cron-lab/jobs/timecheck.sh
0 2 1 * * /root/cron-lab/jobs/backup.sh /root/testdaten
```

## Autorin

Mariam Barakzai, Informatik an der HTL