# Nordlicht GmbH – Backup und Wiederherstellung

## 1. Überblick

Dieses Dokument beschreibt die Backup- und Wiederherstellungsstrategie der Linux-Infrastruktur der Nordlicht GmbH.

Ziel ist es, wichtige Unternehmensdaten und Systemkonfigurationen zu schützen, Backup-Prozesse zu automatisieren, historische Sicherungen aufzubewahren und ein dokumentiertes Verfahren zur dateibasierten Wiederherstellung bereitzustellen.

Die Backup-Lösung basiert auf Bash, Rsync und systemd-Timern.

## 2. Umfang der Datensicherung

Das Backup-Skript sichert folgende Verzeichnisse:

| Quellverzeichnis | Zweck |
|---|---|
| `/srv/nordlicht/` | Abteilungsfreigaben und Unternehmensdaten |
| `/etc/samba/` | Samba-Konfiguration |
| `/etc/nginx/` | Nginx-Konfiguration |
| `/var/www/nordlicht/` | Internes Unternehmensportal |
| `/etc/ssh/` | SSH-Konfiguration und Host-Schlüssel |
| `/etc/ufw/` | Firewall-Konfiguration |
| `/etc/fail2ban/` | Fail2ban-Konfiguration |

Das Verzeichnis `/srv/nordlicht/backups/` wird von der eigenen Sicherung ausgeschlossen, um rekursive Backups zu verhindern.

## 3. Backup-Verzeichnisstruktur

Das Backup-System verwendet folgende Verzeichnisstruktur:

```text id="a3m8fs"
/srv/nordlicht/backups/
├── daily/
├── weekly/
└── logs/
```

Jede Sicherung wird in einem Verzeichnis mit Zeitstempel gespeichert.

Eine Datei namens `.backup-complete` kennzeichnet erfolgreich abgeschlossene Backups.

Die Backup-Verzeichnisse und Protokolldateien sind ausschließlich für root zugänglich.

## 4. Backup-Zeitplan

Zwei systemd-Timer automatisieren die Backup-Prozesse.

| Backup-Typ | Zeitplan | Aufbewahrung |
|---|---|---|
| Täglich | Jeden Tag um 02:00 UTC | 7 Backups |
| Wöchentlich | Jeden Sonntag um 03:00 UTC | 4 Backups |

Beide Timer verwenden `Persistent=true`. Dadurch können verpasste Ausführungen nachgeholt werden, sobald das System wieder verfügbar ist.

## 5. Funktionen des Backup-Skripts

Das Skript `/usr/local/sbin/nordlicht/nordlicht-backup.sh` bietet folgende Funktionen:

- Tägliche und wöchentliche Backup-Modi
- Verzeichnisse mit Zeitstempel
- Rsync-Archivmodus
- Erhaltung von Hardlinks, ACLs, erweiterten Attributen, Eigentümern und Berechtigungen
- Erhaltung numerischer Benutzer- und Gruppen-IDs
- Protokollierung über `tee`
- Schutz vor parallelen Ausführungen mit `flock`
- Überprüfung der Quellverzeichnisse
- Kennzeichnung erfolgreich abgeschlossener Backups
- Entfernung unvollständiger Backups bei erkannten Fehlern
- Automatische Verwaltung der Aufbewahrungsfristen

Das Skript wird mit Root-Rechten ausgeführt, da geschützte Systemkonfigurationsdateien einschließlich ihrer Metadaten gesichert werden müssen.

## 6. Überprüfung der Backups

Die Backup-Ausführung wurde manuell sowohl im täglichen als auch im wöchentlichen Modus getestet.

Dabei wurden folgende Punkte überprüft:

- Erfolgreiche Ausführung des Backup-Skripts
- Erstellung zeitgestempelter Backup-Verzeichnisse
- Erfolgreiche Verarbeitung der konfigurierten Quellverzeichnisse
- Erstellung der Abschlussmarkierungen
- Ausgabe der Backup-Größe
- Auswertung der Aufbewahrungsrichtlinien

Die systemd-Timer wurden aktiviert und ihre geplanten Ausführungszeiten überprüft.

## 7. Wiederherstellungsverfahren

Die Backup-Lösung unterstützt die dateibasierte Wiederherstellung.

Eine Wiederherstellung sollte in folgenden Schritten erfolgen:

1. Das benötigte Backup auswählen.
2. Prüfen, ob das Backup die Datei `.backup-complete` enthält.
3. Die benötigte Datei oder das Verzeichnis identifizieren.
4. Den Zielpfad vor der Wiederherstellung überprüfen.
5. Die ausgewählten Daten unter Beibehaltung von Berechtigungen und Eigentümern wiederherstellen.
6. Die wiederhergestellte Datei oder den betroffenen Dienst überprüfen.

Beispiel für die Wiederherstellung einer Datei mit Rsync:

```bash id="x9j2vk"
sudo rsync -aHAX --numeric-ids \
  /srv/nordlicht/backups/daily/BACKUP_DIRECTORY/var_www_nordlicht/ \
  /var/www/nordlicht/
```

`BACKUP_DIRECTORY` muss durch den tatsächlichen Namen des Backup-Verzeichnisses ersetzt werden.

Dieses Beispiel stellt das gesicherte Website-Verzeichnis wieder her. Der Zielpfad muss vor der Ausführung sorgfältig überprüft werden.

## 8. Sicherheitsaspekte

Das Backup-System enthält sensible Konfigurationsdateien, insbesondere SSH-Host-Schlüssel.

Daher gelten folgende Maßnahmen:

- Backup-Verzeichnisse sind ausschließlich für root zugänglich.
- Backup-Archive dürfen nicht in das Git-Repository aufgenommen werden.
- Private Schlüssel und Zugangsdaten dürfen niemals veröffentlicht werden.
- Der Backup-Speicher muss vor unbefugtem Zugriff geschützt werden.
- Für Produktionsumgebungen sollte eine externe oder ausgelagerte Backup-Replikation vorgesehen werden.

## 9. Einschränkungen

Die implementierte Lösung speichert Backups lokal auf demselben Server.

Sie bietet keine:

- Externe Backup-Replikation
- Unveränderbare Backup-Speicherung
- Automatisierte vollständige Systemwiederherstellung
- Hochverfügbare Speicherlösung
- Vollständige Disaster-Recovery-Umgebung

Eine produktive Bereitstellung sollte ein unabhängiges Backup-Ziel und regelmäßig getestete Wiederherstellungsverfahren umfassen.

## 10. Fazit

Die Backup-Infrastruktur bietet geplante tägliche und wöchentliche Sicherungen, Aufbewahrungsverwaltung, Ausführungsprotokolle und dateibasierte Wiederherstellungsmöglichkeiten.

Sie demonstriert praktische Kenntnisse in der Backup-Administration und Wiederherstellungsplanung für eine Linux-Serverumgebung.
