# Nordlicht GmbH – Infrastrukturarchitektur

## 1. Überblick

Die Infrastruktur der Nordlicht GmbH ist eine simulierte IT-Umgebung für ein kleines bis mittelständisches Unternehmen (KMU), die auf Ubuntu Server basiert.

Die Architektur stellt eine zentrale Serververwaltung, interne Webdienste, abteilungsbezogene Dateifreigaben, containerisierte Anwendungen, automatisierte Backups und Infrastruktur-Monitoring bereit.

Der Schwerpunkt liegt auf Sicherheit, Wartbarkeit, klarer Dienstetrennung und zuverlässigem Betrieb.

## 2. Logische Architektur

Die Infrastruktur ist in folgende logische Ebenen unterteilt:

### Administrationsebene

Zuständig für die sichere Serververwaltung und Wartung.

Komponenten:
- OpenSSH
- Verwaltung von Linux-Benutzern und -Gruppen
- Sudo-Berechtigungsverwaltung
- Verwaltung von systemd-Diensten
- Bash-Administrationsskripte

### Sicherheitsebene

Zuständig für die Zugriffskontrolle und den Schutz der Systemdienste.

Komponenten:
- UFW-Host-Firewall
- Fail2ban zum Schutz des SSH-Dienstes
- SSH-Authentifizierung mit öffentlichen Schlüsseln
- Automatische Sicherheitsupdates
- Linux-Dateiberechtigungen und ACLs
- Samba-Zugriffsbeschränkungen
- Sicherheitskonfigurationen für Docker-Container

### Anwendungs- und Dateidienste

Stellen interne Dienste für die Unternehmensabteilungen bereit.

Komponenten:
- Internes Unternehmensportal mit Nginx
- Abteilungsfreigaben über Samba
- Gemeinsames Samba-Verzeichnis
- Podinfo-Containeranwendung

### Monitoring-Ebene

Erfasst und visualisiert Betriebsmetriken.

Komponenten:
- Node Exporter
- Prometheus
- Grafana

### Backup- und Automatisierungsebene

Automatisiert wiederkehrende Infrastrukturaufgaben.

Komponenten:
- Rsync-Backup-Skript
- Tägliche und wöchentliche systemd-Timer
- Backup-Aufbewahrungsrichtlinien
- Infrastruktur-Health-Check-Skript
- Protokollierung im systemd-Journal

## 3. Dienstearchitektur

| Dienst | Bereitstellung | Aufgabe |
|---|---|---|
| OpenSSH | Nativer Systemdienst | Sichere Fernadministration |
| UFW | Host-Firewall | Filterung des Netzwerkverkehrs |
| Fail2ban | Nativer Systemdienst | Schutz vor SSH-Angriffen |
| Nginx | Nativer Systemdienst | Internes Unternehmensportal |
| Samba | Nativer Systemdienst | Abteilungsbezogene Dateifreigaben |
| Podinfo | Docker-Container | Containerisierte Anwendung |
| Node Exporter | Docker-Container | Erfassung von Systemmetriken |
| Prometheus | Docker-Container | Sammlung und Speicherung von Metriken |
| Grafana | Nativer Systemdienst | Visualisierung des Monitorings |

## 4. Netzwerk- und Zugriffskonzept

Der Server verwendet eine Netzwerkschnittstelle mit DHCP-Konfiguration.

Die verschiedenen Dienste verwenden dedizierte Netzwerkports:

| Port | Protokoll | Dienst | Zugriffskonzept |
|---|---|---|---|
| 22 | TCP | SSH | Autorisierte Administration |
| 80 | TCP | Nginx | Interner Webzugriff |
| 137-138 | UDP | Samba NetBIOS | Auf das erlaubte Subnetz beschränkt |
| 139, 445 | TCP | Samba | Auf das erlaubte Subnetz beschränkt |
| 8080 | TCP | Podinfo | Auf das erlaubte Subnetz beschränkt |
| 9090 | TCP | Prometheus | Nur localhost |
| 3000 | TCP | Grafana | Nur localhost |

Grafana und Prometheus sind nicht direkt aus dem externen Netzwerk erreichbar.

Der administrative Zugriff auf Grafana erfolgt über einen lokalen SSH-Portweiterleitungstunnel.

## 5. Abteilungsbezogenes Berechtigungsmodell

Linux-Gruppen steuern den Zugriff auf die Abteilungsverzeichnisse.

| Abteilung | Linux-Gruppe | Verzeichnis |
|---|---|---|
| Personalabteilung | hr | /srv/nordlicht/departments/hr |
| Finanzabteilung | finance | /srv/nordlicht/departments/finance |
| Allgemeine Mitarbeiter | employees | /srv/nordlicht/departments/general |
| Gemeinsame Ressourcen | nordlicht-shared | /srv/nordlicht/shared |

Die Abteilungsverzeichnisse verwenden restriktive Berechtigungen und das SetGID-Bit, damit neu erstellte Dateien die Gruppenmitgliedschaft des jeweiligen Verzeichnisses übernehmen.

Das gemeinsame Verzeichnis verwendet Standard-ACLs für die Zusammenarbeit.

Das Backup-Verzeichnis ist ausschließlich für root zugänglich.

## 6. Backup-Architektur

Das Backup-System sichert ausgewählte Anwendungsdaten und Systemkonfigurationen.

Die gesicherten Verzeichnisse umfassen:

- /srv/nordlicht/
- /etc/samba/
- /etc/nginx/
- /var/www/nordlicht/
- /etc/ssh/
- /etc/ufw/
- /etc/fail2ban/

Das Backup-Zielverzeichnis lautet:

`/srv/nordlicht/backups/`

Das Backup-System verwendet getrennte Verzeichnisse für tägliche und wöchentliche Sicherungen.

Aufbewahrungsgrenzen:
- 7 tägliche Backups
- 4 wöchentliche Backups

Die Ausführung wird über systemd-Timer geplant.

Das Backup-Verzeichnis wird von der eigenen Sicherung ausgeschlossen, um rekursive Kopiervorgänge zu verhindern.

## 7. Monitoring-Architektur

Node Exporter erfasst Metriken des Betriebssystems.

Prometheus sammelt Metriken von Node Exporter und seinem eigenen Monitoring-Endpunkt.

Grafana verbindet sich mit Prometheus und visualisiert die erfassten Daten.

Das Monitoring-Dashboard ist für folgende Kennzahlen ausgelegt:

- CPU-Auslastung
- Arbeitsspeicherauslastung
- Auslastung des Root-Dateisystems
- Eingehender Netzwerkverkehr
- Ausgehender Netzwerkverkehr
- Systemlaufzeit

Die Datenaufbewahrung von Prometheus ist auf maximal sieben Tage und eine Speichergröße von 512 MB begrenzt.

## 8. Container-Architektur

Docker Engine stellt die Container-Laufzeitumgebung bereit.

Docker Compose verwaltet die Anwendungs- und Monitoring-Container.

Die bereitgestellten Container umfassen:

- Podinfo
- Node Exporter
- Prometheus

Zu den Sicherheitsmaßnahmen gehören schreibgeschützte Container-Dateisysteme, eingeschränkte Linux-Capabilities und die Sicherheitsoption `no-new-privileges`.

Prometheus ist ausschließlich auf localhost veröffentlicht. Podinfo ist an die konfigurierte IPv4-Adresse des Servers gebunden.

## 9. Architekturentscheidungen

Die Architektur basiert auf einem einzelnen Server und ist für eine praktische Laborumgebung konzipiert.

Wichtige Entscheidungen:

- Native Systemdienste werden eingesetzt, wenn sie eine einfache Integration in das Betriebssystem ermöglichen.
- Docker wird für isolierte Anwendungs- und Monitoring-Workloads verwendet.
- Administrationsoberflächen werden nicht direkt im Netzwerk veröffentlicht.
- Der Zugriff auf Abteilungsdaten wird über Linux-Berechtigungen und Gruppen gesteuert.
- Backup- und Health-Check-Prozesse werden automatisiert.
- Umgebungsspezifische Netzwerkeinstellungen werden außerhalb des öffentlichen Repositorys gespeichert.

## 10. Einschränkungen

Diese Implementierung ist eine Laborumgebung mit einem einzelnen Server.

Sie bietet keine:
- Hochverfügbarkeit
- Automatische Failover-Mechanismen
- Verteilten Speicher
- Redundanten Netzwerkpfade
- Externe Backup-Replikation

Diese Funktionen würden bei einer größeren Produktionsumgebung berücksichtigt werden.
