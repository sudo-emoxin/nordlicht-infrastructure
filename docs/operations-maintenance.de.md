# Nordlicht GmbH – Betrieb und Wartung

## 1. Zweck

Dieses Dokument beschreibt die regelmäßigen Administrations- und Wartungsabläufe für die Linux-Infrastruktur der Nordlicht GmbH.

Es enthält praktische Befehle zur Überprüfung des Dienstestatus, zur Überwachung der Systemressourcen, zur Analyse von Protokollen, zur Verwaltung von Backups und zur grundlegenden Fehlerbehebung.

## 2. Dienstverwaltung

Mit den folgenden Befehlen können Systemdienste überprüft und verwaltet werden.

Status eines einzelnen Dienstes überprüfen:

```bash
sudo systemctl status nginx
```

Mehrere Dienste überprüfen:

```bash
sudo systemctl is-active ssh nginx smbd docker fail2ban grafana-server
```

Einen Dienst bei Bedarf neu starten:

```bash
sudo systemctl restart nginx
```

Einen Dienst nach einer validierten Konfigurationsänderung neu laden:

```bash
sudo systemctl reload nginx
```

Vor dem Neustart oder Neuladen eines Dienstes sollte die Konfiguration mit dem entsprechenden Prüfwerkzeug validiert werden, sofern ein solches verfügbar ist.

## 3. Überwachung der Systemressourcen

### Festplattenauslastung

Dateisystemkapazität überprüfen:

```bash
df -h
```

Speicherverbrauch auf Verzeichnisebene untersuchen:

```bash
sudo du -xhd1 /
```

Das Root-Dateisystem sollte regelmäßig überwacht werden. Unerwartetes Speicherwachstum muss untersucht werden, bevor der verfügbare Speicherplatz kritisch knapp wird.

### Arbeitsspeicher

RAM- und Swap-Auslastung überprüfen:

```bash
free -h
```

Prozesse mit dem höchsten Speicherverbrauch anzeigen:

```bash
ps aux --sort=-%mem | head
```

### CPU-Auslastung

Laufende Prozesse untersuchen:

```bash
top
```

Anzahl der verfügbaren Verarbeitungseinheiten anzeigen:

```bash
nproc
```

## 4. Netzwerküberwachung

Netzwerkschnittstellen und IP-Adressen anzeigen:

```bash
ip -br addr
```

Routing-Tabelle anzeigen:

```bash
ip route
```

Netzwerkverbindung überprüfen:

```bash
ping -c 4 1.1.1.1
```

DNS-Auflösung überprüfen:

```bash
getent hosts archive.ubuntu.com
```

Aktive TCP- und UDP-Sockets anzeigen:

```bash
sudo ss -tulpn
```

## 5. Protokollverwaltung

Aktuelle Systemmeldungen mit Warnungen oder höherer Priorität anzeigen:

```bash
sudo journalctl -p warning -n 50
```

Protokolle eines bestimmten Dienstes anzeigen:

```bash
sudo journalctl -u nginx -n 50
```

Dienstprotokolle in Echtzeit verfolgen:

```bash
sudo journalctl -u docker -f
```

Nginx-Zugriffs- und Fehlerprotokolle überprüfen:

```bash
sudo tail -n 50 /var/log/nginx/nordlicht_access.log
sudo tail -n 50 /var/log/nginx/nordlicht_error.log
```

Fail2ban-Status überprüfen:

```bash
sudo fail2ban-client status
sudo fail2ban-client status sshd
```

## 6. Backup-Verwaltung

Tägliches Backup manuell starten:

```bash
sudo /usr/local/sbin/nordlicht/nordlicht-backup.sh daily
```

Wöchentliches Backup manuell starten:

```bash
sudo /usr/local/sbin/nordlicht/nordlicht-backup.sh weekly
```

Geplante Backup-Timer anzeigen:

```bash
systemctl list-timers --all | grep nordlicht
```

Backup-Verzeichnisse überprüfen:

```bash
sudo ls -lah /srv/nordlicht/backups/daily
sudo ls -lah /srv/nordlicht/backups/weekly
```

Backup-Protokolle anzeigen:

```bash
sudo ls -lah /srv/nordlicht/backups/logs
```

Ein Backup gilt erst dann als vollständig, wenn die Markierungsdatei `.backup-complete` vorhanden ist.

## 7. Monitoring-Betrieb

Prometheus-Status überprüfen:

```bash
curl -fsS http://127.0.0.1:9090/-/healthy
```

Docker-Container überprüfen:

```bash
sudo docker compose -f /opt/nordlicht/monitoring/compose.yaml ps
```

Container-Protokolle untersuchen:

```bash
sudo docker logs --tail 50 nordlicht-prometheus
sudo docker logs --tail 50 nordlicht-node-exporter
sudo docker logs --tail 50 nordlicht-podinfo
```

Grafana ist ausschließlich an localhost gebunden und wird vom Laptop aus über eine SSH-Portweiterleitung aufgerufen.

## 8. Docker-Verwaltung

Laufende Container anzeigen:

```bash
sudo docker ps
```

Ressourcenverbrauch der Container überprüfen:

```bash
sudo docker stats --no-stream
```

Docker-Speicherverbrauch anzeigen:

```bash
sudo docker system df
```

Eine Compose-Konfiguration validieren:

```bash
sudo docker compose -f /opt/nordlicht/podinfo/compose.yaml config
```

Eine validierte Compose-Konfiguration anwenden:

```bash
sudo docker compose -f /opt/nordlicht/podinfo/compose.yaml up -d
```

Images, Volumes oder Container dürfen nicht entfernt werden, ohne zuvor ihren Zweck und ihre Abhängigkeiten zu überprüfen.

## 9. Sicherheitswartung

Firewall-Status überprüfen:

```bash
sudo ufw status verbose
```

Fail2ban-Status überprüfen:

```bash
sudo fail2ban-client status sshd
```

Verfügbare Paketupdates prüfen:

```bash
sudo apt update
apt list --upgradable
```

Status des automatischen Update-Dienstes überprüfen:

```bash
systemctl status unattended-upgrades
```

SSH-Konfiguration vor Änderungen überprüfen:

```bash
sudo sshd -t
sudo sshd -T
```

Bei Änderungen am Remote-Zugriff sollte eine bestehende SSH-Sitzung geöffnet bleiben. Vor dem Schließen der ursprünglichen Sitzung muss eine neue Verbindung erfolgreich getestet werden.

## 10. Automatisierter Health Check

Das Infrastruktur-Health-Check-Skript ausführen:

```bash
sudo /usr/local/sbin/nordlicht/nordlicht-health-check.sh
```

Die letzte systemd-Ausführung überprüfen:

```bash
sudo journalctl -u nordlicht-health-check.service -n 100
```

Der Health Check meldet PASS-, WARN- und FAIL-Ergebnisse für die konfigurierten Infrastrukturkomponenten.

## 11. Wartungsempfehlungen

Empfohlene regelmäßige Wartungsaktivitäten:

| Häufigkeit | Aktivität |
|---|---|
| Täglich | Health-Check-Ergebnisse und Backup-Status überprüfen |
| Wöchentlich | Festplattenauslastung, Dienstprotokolle und Sicherheitsupdates überprüfen |
| Monatlich | Benutzerkonten, Zugriffsrechte und Firewall-Regeln überprüfen |
| Regelmäßig | Dateibasierte Wiederherstellungstests durchführen |
| Nach Konfigurationsänderungen | Konfiguration validieren und Dienstfunktion überprüfen |
| Nach Systemupdates | Dienstestatus überprüfen und Remote-Zugriff bestätigen |

## 12. Betriebshinweise

- SSH-Zugriff während der Remote-Administration aufrechterhalten.
- Konfigurationsdateien vor dem Neustart von Diensten validieren.
- Backup-Daten und private Schlüssel schützen.
- Verfügbaren Speicherplatz vor der Installation zusätzlicher Dienste überwachen.
- Interne Monitoring-Schnittstellen nicht direkt im externen Netzwerk veröffentlichen.
- Wesentliche Konfigurationsänderungen dokumentieren.
- Wiederherstellungsverfahren testen, anstatt die Nutzbarkeit von Backups vorauszusetzen.

## 13. Fazit

Diese Verfahren bieten eine einheitliche Grundlage für die regelmäßige Administration, Überwachung, Sicherheitswartung und Backup-Verwaltung.

Die regelmäßige Durchführung dieser Kontrollen trägt zur Zuverlässigkeit und Betriebsstabilität der Linux-Infrastruktur der Nordlicht GmbH bei.
