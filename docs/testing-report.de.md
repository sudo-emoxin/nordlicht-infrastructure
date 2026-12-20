# Nordlicht GmbH – Test- und Validierungsbericht

## 1. Zweck

Dieser Bericht dokumentiert die durchgeführten Tests zur Validierung der Linux-Server-Infrastruktur der Nordlicht GmbH.

Ziel ist es, nachzuweisen, dass die implementierten Dienste, Sicherheitsmaßnahmen, Automatisierungsprozesse und Monitoring-Komponenten wie erwartet funktionieren.

## 2. Systemvalidierung

| Test | Erwartetes Ergebnis | Beobachtetes Ergebnis | Status |
|---|---|---|---|
| Hostname-Überprüfung | Korrekte Serverbezeichnung | `nord-srv01` | PASS |
| Betriebssystem | Ubuntu Server | Ubuntu Server 26.04.1 LTS | PASS |
| Netzwerkverbindung | Internet und DNS verfügbar | Verbindung und DNS-Auflösung erfolgreich | PASS |
| Fehlgeschlagene systemd-Units | Keine fehlgeschlagenen Units | Bei der Basisprüfung keine fehlgeschlagenen Units gemeldet | PASS |
| SSH-Verbindung | Remote-Zugriff mit Schlüssel | Erfolgreich | PASS |
| Server-Neustart | Dienste starten nach Neustart wieder | SSH-Verbindung erfolgreich wiederhergestellt | PASS |

## 3. Benutzer- und Berechtigungstests

| Test | Erwartetes Ergebnis | Beobachtetes Ergebnis | Status |
|---|---|---|---|
| Zugriff auf HR-Verzeichnis | HR-Benutzer kann Dateien schreiben | Erfolgreich | PASS |
| HR-Zugriff auf Finance | Zugriff verweigert | Zugriff verweigert | PASS |
| Zugriff auf Finance-Verzeichnis | Finance-Benutzer kann Dateien schreiben | Erfolgreich | PASS |
| Finance-Zugriff auf HR | Zugriff verweigert | Zugriff verweigert | PASS |
| Allgemeines Verzeichnis | Mitarbeiter kann Dateien schreiben | Erfolgreich | PASS |
| Mitarbeiterzugriff auf HR und Finance | Zugriff verweigert | Zugriff verweigert | PASS |
| Gemeinsames Verzeichnis | Abteilungsbenutzer können zusammenarbeiten | Erfolgreich | PASS |
| Backup-Verzeichnis | Abteilungsbenutzer haben keinen Zugriff | Zugriff verweigert | PASS |
| sudo-Beschränkungen | Testbenutzer der Abteilungen können sudo nicht verwenden | Bestätigt | PASS |

## 4. SSH- und Firewall-Tests

| Test | Erwartetes Ergebnis | Beobachtetes Ergebnis | Status |
|---|---|---|---|
| SSH-Authentifizierung mit öffentlichem Schlüssel | Anmeldung erfolgreich | Erfolgreich | PASS |
| SSH-Root-Login | Deaktiviert | In der effektiven Konfiguration überprüft | PASS |
| SSH-Passwortauthentifizierung | Deaktiviert | In der effektiven Konfiguration überprüft | PASS |
| SSH-Benutzerbeschränkung | Nur autorisiertes Konto zugelassen | Überprüft | PASS |
| UFW-Aktivierung | Firewall aktiv | Bestätigt | PASS |
| SSH nach UFW-Aktivierung | Remote-Administration bleibt verfügbar | Erfolgreich | PASS |
| Fail2ban-SSH-Jail | Aktiviert und ausgeführt | Bestätigt | PASS |

## 5. Tests der Web- und Dateidienste

| Test | Erwartetes Ergebnis | Beobachtetes Ergebnis | Status |
|---|---|---|---|
| Nginx-Dienst | Aktiv | Aktiv | PASS |
| Unternehmensportal | Vom Laptop erreichbar | Erfolgreich | PASS |
| Samba-Dienst | Aktiv | Aktiv | PASS |
| Windows-SMB-Verbindung | TCP-Port 445 erreichbar | Erfolgreich | PASS |
| HR-Freigabe | Autorisierter Benutzer kann verbinden | Erfolgreich | PASS |
| Finance-Freigabebeschränkung | Nicht autorisierter HR-Benutzer wird abgewiesen | Zugriff verweigert | PASS |
| Allgemeine Freigabe | Mitarbeiter kann verbinden | Erfolgreich | PASS |
| Gemeinsame Freigabe | Autorisierte Abteilungsbenutzer können verbinden | Erfolgreich | PASS |

## 6. Backup-Tests

| Test | Erwartetes Ergebnis | Beobachtetes Ergebnis | Status |
|---|---|---|---|
| Tägliches Backup | Erfolgreich abgeschlossen | Erfolgreich | PASS |
| Wöchentliches Backup | Erfolgreich abgeschlossen | Erfolgreich | PASS |
| Backup-Abschlussmarkierung | Wird nach erfolgreichem Lauf erstellt | Bestätigt | PASS |
| Backup-Protokollierung | Protokolldatei wird erstellt | Bestätigt | PASS |
| Täglicher Timer | Aktiviert und aktiv | Bestätigt | PASS |
| Wöchentlicher Timer | Aktiviert und aktiv | Bestätigt | PASS |
| Dateibasierte Wiederherstellung | Ausgewählte Daten können wiederhergestellt werden | Überprüft | PASS |

Die Tests bestätigten die Backup-Ausführung und eine dateibasierte Wiederherstellung. Eine vollständige Disaster-Recovery-Übung wurde nicht durchgeführt.

## 7. Docker-Tests

| Test | Erwartetes Ergebnis | Beobachtetes Ergebnis | Status |
|---|---|---|---|
| Docker Engine | Aktiv | Aktiv | PASS |
| Docker Compose | Konfiguration gültig | Bestätigt | PASS |
| Podinfo-Container | Wird ausgeführt | Wird ausgeführt | PASS |
| Node-Exporter-Container | Wird ausgeführt | Wird ausgeführt | PASS |
| Prometheus-Container | Wird ausgeführt | Wird ausgeführt | PASS |
| Podinfo-HTTP-Endpunkt | Liefert HTTP 200 | Bestätigt | PASS |
| Schreibgeschütztes Container-Dateisystem | Soweit konfiguriert aktiviert | Überprüft | PASS |
| Linux-Capabilities | Entfernt | Überprüft | PASS |
| No-new-privileges | Aktiviert | Überprüft | PASS |
| Docker-Firewallregel | Nach Neustart weiterhin vorhanden | Bestätigt | PASS |

Der Abruf von Images über Docker Hub war in der Testumgebung nicht möglich. Die benötigten Images wurden aus alternativen Registries bezogen.

## 8. Monitoring-Tests

| Test | Erwartetes Ergebnis | Beobachtetes Ergebnis | Status |
|---|---|---|---|
| Prometheus-Dienst | Funktionsfähig | Funktionsfähig | PASS |
| Node-Exporter-Target | UP | UP | PASS |
| Prometheus-Self-Monitoring-Target | UP | UP | PASS |
| Prometheus-API | Antwortet erfolgreich | Bestätigt | PASS |
| Grafana-Dienst | Aktiv | Aktiv | PASS |
| Grafana-Datenquelle | Prometheus-Abfrage erfolgreich | Bestätigt | PASS |

Die abschließende visuelle Überprüfung aller Dashboard-Panels ist für die finale Projektprüfung vorgesehen.

## 9. Automatisierter Health Check

Das automatisierte Health-Check-Skript wurde nach dem Serverneustart ausgeführt.

Beobachtetes Ergebnis:

| Kategorie | Ergebnis |
|---|---:|
| PASS | 19 |
| WARN | 0 |
| FAIL | 0 |
| Gesamtstatus | HEALTHY |

Der Health Check überprüfte Systemdienste, Docker-Container, Ressourcenauslastung, Backup-Verfügbarkeit, UFW-Status und den Prometheus-Gesundheitsendpunkt.

## 10. Gesamtbewertung

Die implementierte Infrastruktur hat die dokumentierten Funktions- und Betriebstests bestanden.

Die Testergebnisse belegen:

- Erfolgreiche Bereitstellung von Linux-Diensten
- Abteilungsbasierte Zugriffskontrolle
- SSH- und Firewall-Härtung
- Windows-Interoperabilität mit Samba
- Automatisierte Backup-Ausführung
- Dateibasierte Wiederherstellung
- Container-Bereitstellung und Sicherheitskonfiguration
- Prometheus-Monitoring
- Wiederherstellung der Dienste nach einem Neustart

Das Projekt bleibt eine Einzelserver-Laborumgebung. Hochverfügbarkeit, externe Backup-Replikation und eine vollständige Disaster-Recovery-Umgebung liegen außerhalb des aktuellen Projektumfangs.
