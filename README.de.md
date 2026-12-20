# Nordlicht GmbH – Enterprise Linux Server Infrastructure

Eine praxisorientierte Linux-Server-Infrastruktur für ein mittelständisches Unternehmen. Dieses Projekt demonstriert die Planung, Implementierung, Absicherung, Überwachung und Wartung einer zentralen IT-Umgebung mit Ubuntu Server.

**Projektstatus:** Implementierung abgeschlossen – abschließende Dokumentations- und Sichtprüfung noch ausstehend.

---

## Projektübersicht

Ziel dieses Projekts ist der Aufbau einer realistischen Linux-Server-Infrastruktur für die fiktive Nordlicht GmbH.

Die Umgebung stellt zentrale IT-Dienste für verschiedene Unternehmensabteilungen bereit und berücksichtigt dabei Sicherheit, Zugriffskontrolle, Datensicherung, Automatisierung und Systemüberwachung.

Das Projekt wurde als praxisorientiertes Portfolio-Projekt für den Ausbildungsberuf **Fachinformatiker für Systemintegration** entwickelt.

### Ziele

- Aufbau und Administration eines Ubuntu-Servers
- Verwaltung von Benutzern, Gruppen und Dateiberechtigungen
- Absicherung des SSH-Fernzugriffs
- Konfiguration einer Firewall und eines Intrusion-Prevention-Mechanismus
- Bereitstellung interner Web- und Dateidienste
- Implementierung automatisierter Backups
- Containerisierung ausgewählter Anwendungen
- Einrichtung einer Monitoring-Infrastruktur
- Automatisierung von Wartungs- und Kontrollaufgaben
- Erstellung technischer Dokumentation in Deutsch und Englisch

---

## Infrastruktur und Technologien

| Bereich | Technologie |
|---|---|
| Betriebssystem | Ubuntu Server 26.04.1 LTS |
| Virtualisierung | VMware Workstation |
| Fernadministration | OpenSSH |
| Firewall | UFW |
| SSH-Schutz | Fail2ban |
| Webserver | Nginx |
| Dateiserver | Samba |
| Dateisystem und Volumes | LVM |
| Backup | Rsync |
| Automatisierung | Bash |
| Aufgabenplanung | systemd Services und Timer |
| Containerisierung | Docker Engine |
| Container-Orchestrierung | Docker Compose |
| Monitoring | Prometheus |
| Systemmetriken | Node Exporter |
| Monitoring-Dashboard | Grafana |
| Versionsverwaltung | Git |

### Architektur

Die Infrastruktur besteht aus einem zentralen Ubuntu-Server, der mehrere interne Unternehmensdienste bereitstellt.

- Nginx stellt das interne Unternehmensportal bereit.
- Samba stellt Abteilungsfreigaben mit rollenbasierten Berechtigungen bereit.
- OpenSSH ermöglicht die sichere Fernadministration.
- UFW kontrolliert eingehende Netzwerkverbindungen.
- Fail2ban schützt den SSH-Dienst vor wiederholten fehlgeschlagenen Anmeldeversuchen.
- Docker betreibt ausgewählte Anwendungen in isolierten Containern.
- Prometheus sammelt Systemmetriken.
- Node Exporter stellt Host-Metriken bereit.
- Grafana visualisiert die Monitoring-Daten.
- Rsync erstellt lokale tägliche und wöchentliche Backups.
- systemd Timer automatisieren wiederkehrende Aufgaben.

Grafana wird direkt auf Ubuntu installiert. Prometheus und Node Exporter laufen als Docker-Container.

---

## Sicherheitskonzept

Die Infrastruktur verwendet mehrere Sicherheitsebenen.

### SSH-Härtung

- SSH-Protokollversion 2
- Anmeldung ausschließlich mit SSH-Schlüsseln
- Passwortauthentifizierung deaktiviert
- Root-Login deaktiviert
- Maximale Anzahl fehlgeschlagener Authentifizierungsversuche begrenzt
- Zugriff auf den Benutzer `emoxin` beschränkt
- X11-Forwarding deaktiviert

### Firewall

UFW ist mit folgenden Standardrichtlinien konfiguriert:

- Eingehende Verbindungen standardmäßig blockiert
- Ausgehende Verbindungen erlaubt
- SSH-Verbindungen erlaubt
- HTTP-Verbindungen für das interne Portal erlaubt
- Samba-Zugriff auf das vorgesehene interne Netzwerk beschränkt

### Fail2ban

Fail2ban überwacht fehlgeschlagene SSH-Anmeldeversuche.

| Einstellung | Wert |
|---|---|
| Jail | sshd |
| Max. Fehlversuche | 3 |
| Beobachtungszeitraum | 10 Minuten |
| Sperrzeit | 1 Stunde |

### Benutzer- und Berechtigungsverwaltung

Benutzer und Gruppen werden nach Abteilungen organisiert:

- `hr`
- `finance`
- `employees`
- `it-admins`
- `nordlicht-shared`

Administrationsrechte sind auf den vorgesehenen Administrator beschränkt.

Abteilungsfreigaben sind durch Linux-Dateiberechtigungen und Samba-Zugriffskontrollen geschützt.

### Container-Sicherheit

Die bereitgestellten Container verwenden unter anderem:

- Read-only Root Filesystem
- Entfernte Linux Capabilities
- `no-new-privileges`
- Begrenzte Netzwerkfreigaben
- Beschränkten Zugriff auf veröffentlichte Dienste

---

## Netzwerk- und Dienstübersicht

| Dienst | Port | Zugriff |
|---|---:|---|
| SSH | 22/TCP | Administrativer Fernzugriff |
| HTTP | 80/TCP | Internes Unternehmensportal |
| Samba | 137–138/UDP | Internes Netzwerk |
| Samba | 139, 445/TCP | Interne Dateifreigaben |
| Podinfo | 8080/TCP | Beschränkt auf das konfigurierte interne Netzwerk |
| Prometheus | 9090/TCP | Nur lokal auf dem Server |
| Grafana | 3000/TCP | Nur lokal auf dem Server; Zugriff über SSH-Tunnel |
| Node Exporter | 9100/TCP | Interne Docker-Kommunikation |

Die tatsächlichen Netzwerkparameter werden bei der Bereitstellung über Umgebungsdateien angepasst.

---

## Samba – Abteilungsfreigaben

Der Dateiserver stellt vier Freigaben bereit:

| Freigabe | Berechtigte Gruppe | Zweck |
|---|---|---|
| HR | `hr` | Personalabteilung |
| Finance | `finance` | Finanzabteilung |
| General | `employees` | Allgemeine Abteilungsdaten |
| Shared | `nordlicht-shared` | Gemeinsame Dateien |

Die Zugriffsrechte wurden mit separaten Testbenutzern überprüft.

Die Tests bestätigten:

- Berechtigte Benutzer können Dateien erstellen.
- Benutzer anderer Abteilungen erhalten keinen Zugriff auf geschützte Freigaben.
- Gemeinsame Dateien können von Mitgliedern der Shared-Gruppe bearbeitet werden.
- Gastzugriff ist deaktiviert.

---

## Backup und Wiederherstellung

Das Backup-System verwendet Rsync und Bash.

### Gesicherte Verzeichnisse

- `/srv/nordlicht/`
- `/etc/samba/`
- `/etc/nginx/`
- `/var/www/nordlicht/`
- `/etc/ssh/`
- `/etc/ufw/`
- `/etc/fail2ban/`

Das Backup-Verzeichnis selbst wird von der Sicherung ausgeschlossen, um rekursive Backups zu vermeiden.

### Backup-Zeitplan

| Backup-Typ | Zeitplan | Aufbewahrung |
|---|---|---|
| Daily | Täglich um 02:00 UTC | 7 Sicherungen |
| Weekly | Sonntags um 03:00 UTC | 4 Sicherungen |

Die Ausführung erfolgt über systemd Services und Timer.

### Sicherheitsmaßnahmen

- Backup-Verzeichnisse sind nur für root zugänglich.
- Unvollständige Sicherungen werden bei einem erkannten Fehler entfernt.
- Erfolgreiche Backups erhalten eine `.backup-complete`-Datei.
- Alte Sicherungen werden anhand der Aufbewahrungsrichtlinie entfernt.
- Ein Lock-Mechanismus verhindert parallele Backup-Prozesse.

### Wiederherstellung

Ein dateibasierter Restore-Test wurde erfolgreich durchgeführt.

**Einschränkung:** Die Backups werden lokal auf demselben Server gespeichert. Es gibt keine externe oder Offsite-Replikation. Ein vollständiger Disaster-Recovery-Test mit Wiederherstellung sämtlicher Dienste wurde nicht durchgeführt.

---

## Docker und Container-Infrastruktur

Docker Engine und Docker Compose werden für ausgewählte Anwendungen verwendet.

### Podinfo

Podinfo dient als Beispielanwendung für den Containerbetrieb.

Eigenschaften:

- Docker-Container mit automatischem Neustart
- Read-only Root Filesystem
- Entfernte Linux Capabilities
- `no-new-privileges`
- Netzwerkzugriff über eine explizite Server-IP
- Zugriffsbeschränkung über eine zusätzliche Docker-Firewall-Regel

### Monitoring-Container

Folgende Komponenten laufen in Docker:

- Prometheus
- Node Exporter

Prometheus speichert Metriken mit einer Aufbewahrungsdauer von sieben Tagen und einer maximalen Speichergröße von 512 MB.

Node Exporter stellt Systemmetriken des Ubuntu-Servers bereit.

### Hinweis zur Registry

Docker-Hub-Zugriffe waren in der verwendeten Testumgebung durch HTTP-403-Antworten eingeschränkt. Daher wurden verfügbare Images aus alternativen vertrauenswürdigen Registries bezogen, darunter GitHub Container Registry und Quay.io.

---

## Monitoring und Observability

Die Monitoring-Umgebung besteht aus Prometheus, Node Exporter und Grafana.

### Prometheus

Prometheus sammelt und speichert Metriken des Servers.

Konfiguration:

- Datenaufbewahrung: 7 Tage
- Maximale TSDB-Größe: 512 MB
- Lokale Bereitstellung auf `127.0.0.1:9090`

### Node Exporter

Node Exporter stellt unter anderem folgende Host-Metriken bereit:

- CPU-Auslastung
- Arbeitsspeichernutzung
- Dateisystemauslastung
- Netzwerkverkehr
- Systeminformationen

### Grafana

Grafana ist direkt auf dem Server installiert und verwendet Prometheus als Datenquelle.

Das Dashboard **Nordlicht GmbH - Infrastructure Monitoring** umfasst sechs Panels:

1. CPU Usage
2. RAM Usage
3. Disk Usage
4. Network Receive
5. Network Transmit
6. System Uptime

Grafana ist an `127.0.0.1:3000` gebunden. Der Zugriff erfolgt über einen SSH-Tunnel und nicht über eine öffentlich freigegebene Firewall-Regel.

Die abschließende visuelle Prüfung aller Dashboard-Panels ist für die finale Projektkontrolle vorgesehen.

---

## Bash-Automatisierung und Systemwartung

Für wiederkehrende Verwaltungsaufgaben wurden Bash-Skripte entwickelt.

### Backup-Skript

Datei: `scripts/nordlicht-backup.sh`

Aufgaben:

- Tägliche und wöchentliche Sicherungen
- Fehlerbehandlung
- Protokollierung
- Überprüfung der Backup-Verzeichnisse
- Aufbewahrungsrichtlinien
- Schutz vor paralleler Ausführung

### Health-Check-Skript

Datei: `scripts/nordlicht-health-check.sh`

Das Skript überprüft:

- Status wichtiger Systemdienste
- Status der Docker-Container
- Speicherplatznutzung
- Arbeitsspeichernutzung
- Vorhandensein abgeschlossener Backups
- UFW-Status
- Prometheus-Health-Endpunkt

Die Ergebnisse werden als PASS, WARN oder FAIL ausgegeben.

Der Health Check wird täglich über einen systemd Timer ausgeführt. Die Ergebnisse werden im systemd Journal protokolliert.

---

## Automatisierte Wartung

Die Infrastruktur verwendet systemd für die Planung wiederkehrender Aufgaben.

| Komponente | Aufgabe |
|---|---|
| `nordlicht-backup-daily.timer` | Tägliches Backup |
| `nordlicht-backup-weekly.timer` | Wöchentliches Backup |
| `nordlicht-health-check.timer` | Tägliche Systemprüfung |
| `nordlicht-docker-firewall.service` | Einrichtung der Docker-Firewall-Regel |

Die Timer verwenden `Persistent=true`, damit verpasste Ausführungen nach einem Systemstart nachgeholt werden können.

---

## Projektdokumentation

Die technische Dokumentation ist vollständig in deutscher und englischer Sprache verfügbar.

| Thema | Deutsch | Englisch |
|---|---|---|
| Architektur | [architecture.de.md](docs/architecture.de.md) | [architecture.md](docs/architecture.md) |
| Sicherheit | [security.de.md](docs/security.de.md) | [security.md](docs/security.md) |
| Backup und Wiederherstellung | [backup-recovery.de.md](docs/backup-recovery.de.md) | [backup-recovery.md](docs/backup-recovery.md) |
| Testbericht | [testing-report.de.md](docs/testing-report.de.md) | [testing-report.md](docs/testing-report.md) |
| Betrieb und Wartung | [operations-maintenance.de.md](docs/operations-maintenance.de.md) | [operations-maintenance.md](docs/operations-maintenance.md) |
| Fehlerbehebung | [troubleshooting.de.md](docs/troubleshooting.de.md) | [troubleshooting.md](docs/troubleshooting.md) |
| Konfigurationsreferenz | [configuration-reference.de.md](docs/configuration-reference.de.md) | [configuration-reference.md](docs/configuration-reference.md) |

---

## Repository-Struktur

```text
nordlicht-infrastructure/
│
├── docker/
│   ├── monitoring/
│   │   ├── compose.yaml
│   │   └── prometheus/
│   │       └── prometheus.yml
│   │
│   └── podinfo/
│       └── compose.yaml
│
├── docs/
│   ├── architecture.md
│   ├── architecture.de.md
│   ├── backup-recovery.md
│   ├── backup-recovery.de.md
│   ├── configuration-reference.md
│   ├── configuration-reference.de.md
│   ├── operations-maintenance.md
│   ├── operations-maintenance.de.md
│   ├── security.md
│   ├── security.de.md
│   ├── testing-report.md
│   ├── testing-report.de.md
│   ├── troubleshooting.md
│   └── troubleshooting.de.md
│
├── scripts/
│   ├── nordlicht-backup.sh
│   └── nordlicht-health-check.sh
│
├── systemd/
│   ├── nordlicht-backup-daily.service
│   ├── nordlicht-backup-daily.timer
│   ├── nordlicht-backup-weekly.service
│   ├── nordlicht-backup-weekly.timer
│   ├── nordlicht-docker-firewall.env.example
│   ├── nordlicht-docker-firewall.service
│   ├── nordlicht-health-check.service
│   └── nordlicht-health-check.timer
│
├── .env.example
├── .gitignore
├── README.md
└── README.de.md
```

---

## Bereitstellung

Die Dateien in diesem Repository dienen als portable Projektvorlagen. Netzwerkparameter und lokale Pfade müssen vor der Bereitstellung an die jeweilige Umgebung angepasst werden.

### Voraussetzungen

- Ubuntu Server
- SSH-Zugang mit administrativen Berechtigungen
- Docker Engine
- Docker Compose Plugin
- Git

### Repository klonen

```bash
git clone <repository-url>
cd nordlicht-infrastructure
```

### Podinfo konfigurieren

Die Beispiel-Umgebungsdatei kopieren:

```bash
cp .env.example .env
nano .env
```

Die Variable `NORDLICHT_SERVER_IP` muss auf die tatsächliche Server-IP gesetzt werden.

Anschließend:

```bash
docker compose --env-file .env -f docker/podinfo/compose.yaml config
docker compose --env-file .env -f docker/podinfo/compose.yaml up -d
```

### Monitoring starten

```bash
docker compose -f docker/monitoring/compose.yaml config
docker compose -f docker/monitoring/compose.yaml up -d
```

Grafana wird separat auf dem Ubuntu-Server installiert und konfiguriert.

### Docker-Firewall konfigurieren

Zunächst die Beispiel-Konfiguration an den tatsächlichen Netzwerkaufbau anpassen:

```bash
sudo install -m 600 \
  systemd/nordlicht-docker-firewall.env.example \
  /etc/default/nordlicht-docker-firewall

sudo nano /etc/default/nordlicht-docker-firewall
```

Die Werte für `NORDLICHT_INTERFACE` und `NORDLICHT_ALLOWED_SUBNET` müssen an die tatsächliche Netzwerkschnittstelle und das erlaubte Subnetz angepasst werden.

Danach den Service installieren und aktivieren:

```bash
sudo install -m 644 \
  systemd/nordlicht-docker-firewall.service \
  /etc/systemd/system/nordlicht-docker-firewall.service

sudo systemctl daemon-reload
sudo systemctl enable --now nordlicht-docker-firewall.service
```

### Bash-Skripte installieren

```bash
sudo install -o root -g root -m 750 \
  scripts/nordlicht-backup.sh \
  /usr/local/sbin/nordlicht/nordlicht-backup.sh

sudo install -o root -g root -m 750 \
  scripts/nordlicht-health-check.sh \
  /usr/local/sbin/nordlicht/nordlicht-health-check.sh
```

Die Zielverzeichnisse und Backup-Pfade müssen vor der Ausführung entsprechend vorbereitet werden.

### systemd-Dateien installieren

Die benötigten Service- und Timer-Dateien aus `systemd/` nach `/etc/systemd/system/` kopieren.

Danach:

```bash
sudo systemctl daemon-reload
```

Die gewünschten Timer aktivieren:

```bash
sudo systemctl enable --now \
  nordlicht-backup-daily.timer \
  nordlicht-backup-weekly.timer \
  nordlicht-health-check.timer
```

---

## Tests und Validierung

Die Infrastruktur wurde schrittweise getestet.

### Durchgeführte Tests

| Bereich | Ergebnis |
|---|---|
| SSH-Schlüsselauthentifizierung | Erfolgreich |
| SSH-Passwortauthentifizierung deaktiviert | Bestätigt |
| UFW aktiv | Bestätigt |
| Fail2ban SSH-Jail | Aktiv |
| Nginx-Unternehmensportal | Erreichbar |
| Samba-Abteilungsfreigaben | Zugriffskontrollen erfolgreich |
| Gemeinsame Freigabe | Schreib- und Zugriffstests erfolgreich |
| Backup-Erstellung | Erfolgreich |
| Datei-Wiederherstellung | Erfolgreich |
| Backup-Timer | Aktiv |
| Podinfo-Container | Läuft |
| Docker-Firewall-Service | Aktiv |
| Prometheus | Health-Endpunkt erfolgreich |
| Prometheus Targets | Beide Targets UP |
| Grafana-Datenquelle | Erfolgreich abgefragt |
| Health Check | PASS 19, WARN 0, FAIL 0 |
| Neustartprüfung | Erfolgreich |

### Validierungsbefehle

Bash-Syntax prüfen:

```bash
bash -n scripts/nordlicht-backup.sh
bash -n scripts/nordlicht-health-check.sh
```

Docker Compose prüfen:

```bash
docker compose -f docker/monitoring/compose.yaml config -q
docker compose --env-file .env.example \
  -f docker/podinfo/compose.yaml config -q
```

systemd-Dateien prüfen:

```bash
sudo systemd-analyze verify systemd/*.service systemd/*.timer
```

Git-Änderungen prüfen:

```bash
git diff --check
git status
```

---

## Bekannte Einschränkungen

Dieses Projekt ist eine Labor- und Portfolio-Implementierung. Es ist nicht als produktionsfertige Hochverfügbarkeitsplattform ausgelegt.

Bekannte Einschränkungen:

- Die Umgebung läuft auf einem einzelnen Ubuntu-Server.
- Backups werden lokal gespeichert und nicht extern repliziert.
- Ein vollständiger Disaster-Recovery-Test wurde nicht durchgeführt.
- Die Backup-Aufbewahrungsgrenzen wurden nicht durch einen vollständigen Überschreitungstest validiert.
- Die Docker-Firewall-Regel wurde aus dem erlaubten Netzwerk überprüft; ein separater Test aus einem nicht erlaubten Netzwerk wurde nicht durchgeführt.
- Die visuelle Endkontrolle des Grafana-Dashboards ist noch ausstehend.

Diese Einschränkungen sind bei der Bewertung des Projektumfangs zu berücksichtigen.

---

## Projekt-Lernziele

Im Rahmen dieses Projekts wurden praktische Kenntnisse in folgenden Bereichen aufgebaut und angewendet:

- Linux-Serveradministration
- Benutzer- und Gruppenverwaltung
- Dateisysteme und Berechtigungen
- SSH und sichere Fernadministration
- Firewall-Konfiguration
- Netzwerkdienste
- Webserver und Dateiserver
- Backup- und Wiederherstellungskonzepte
- Docker und Container-Sicherheit
- Monitoring und Observability
- Bash-Scripting
- systemd und Aufgabenplanung
- Technische Dokumentation
- Git und Versionsverwaltung
- Fehlersuche und Systemvalidierung

---

## Abschluss

**Nordlicht GmbH – Enterprise Linux Server Infrastructure** demonstriert den Aufbau und Betrieb einer strukturierten Linux-Serverumgebung mit zentralen Unternehmensdiensten.

Der Schwerpunkt liegt auf sicherer Administration, kontrolliertem Zugriff, automatisierter Wartung, Datensicherung, Containerisierung und Monitoring.

Das Projekt ergänzt das Cisco-Netzwerkinfrastruktur-Projekt und bildet gemeinsam mit diesem eine praktische Grundlage für ein Portfolio im Bereich Systemintegration.
