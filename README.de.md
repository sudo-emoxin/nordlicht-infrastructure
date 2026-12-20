# Nordlicht GmbH – Enterprise Linux Server Infrastructure

Ein eigenständig durchgeführtes Portfolio-Laborprojekt zur Planung, Implementierung, Absicherung, zum Betrieb und zur Dokumentation einer Linux-Serverumgebung für ein simuliertes kleines bis mittleres Unternehmen.

**Zielberuf:** Fachinformatiker für Systemintegration (Ausbildung)  
**Plattform:** Ubuntu Server 26.04 LTS · VMware Workstation · x86-64  
**Dokumentation:** Deutsch und Englisch

[English README](README.md) · [Dokumentationsindex](docs/README.md) · [Projektzusammenfassung](docs/portfolio-summary.de.md) · [CV-Projektbeschreibungen (Deutsch)](docs/cv-project-descriptions.de.md) · [CV Project Descriptions (English)](docs/cv-project-descriptions.md)

## Projektübersicht

Die simulierte Umgebung der Nordlicht GmbH stellt interne Netzwerk- und Infrastrukturdienste bereit. Der Schwerpunkt liegt auf praktischer Linux-Systemadministration, Zugriffskontrolle, Netzwerkdiensten, Sicherheitsmaßnahmen, Backup-Automatisierung, Containern, Monitoring und technischer Dokumentation.

### Technologie-Stack

| Bereich | Technologien |
|---|---|
| Serverbetriebssystem | Ubuntu Server 26.04 LTS |
| Virtualisierung | VMware Workstation |
| Fernadministration | OpenSSH, Ed25519 |
| Sicherheit | UFW, Fail2ban, unattended-upgrades, Linux-Berechtigungen, ACLs |
| Webserver | Nginx |
| Dateiserver | Samba |
| Backup | Rsync, Bash, systemd-Timer |
| Container | Docker Engine, Docker Compose |
| Monitoring | Prometheus, Node Exporter, Grafana OSS |
| Automatisierung | Bash, systemd |
| Versionsverwaltung | Git, GitHub |

## Implementierte Funktionen

- Benutzer und Gruppen für die Abteilungen angelegt und Berechtigungen nach dem Least-Privilege-Prinzip für HR, Finance, General, Shared und Backup eingerichtet.
- SSH gehärtet: Ed25519-Schlüsselauthentifizierung, Passwortanmeldung deaktiviert, Root-Login deaktiviert und erlaubte Benutzer eingeschränkt.
- UFW mit standardmäßig blockierten eingehenden Verbindungen, Fail2ban für SSH und automatischen Sicherheitsupdates konfiguriert.
- Internes Unternehmensportal mit Nginx bereitgestellt.
- Samba-Abteilungsfreigaben eingerichtet und Windows-Anmeldung, Dateierstellung sowie verweigerte abteilungsübergreifende Zugriffe getestet.
- Podinfo, Prometheus und Node Exporter mit Docker Compose bereitgestellt und Container-Sicherheitsoptionen angewendet.
- Grafana nativ installiert und die Weboberfläche an localhost gebunden; der Zugriff erfolgt über einen SSH-Tunnel.
- Tägliche und wöchentliche lokale Backups mit Protokollierung, Abschlussmarkierungen, Sperrmechanismus und Aufbewahrungsregeln automatisiert.
- Bash-Systemprüfung mit systemd-Zeitplanung implementiert; der dokumentierte Lauf endete mit 19 PASS, 0 WARN und 0 FAIL.
- Technische Dokumentation auf Deutsch und Englisch erstellt.

## Monitoring

Prometheus sammelt Host-Metriken von Node Exporter und überwacht zusätzlich seinen eigenen Endpunkt. Grafana verwendet Prometheus als Datenquelle. Das Dashboard ist mit sechs Panels konfiguriert:

1. CPU-Auslastung
2. RAM-Auslastung
3. Auslastung des Root-Dateisystems
4. Eingehender Netzwerkverkehr
5. Ausgehender Netzwerkverkehr
6. Systemlaufzeit

Prometheus ist an `127.0.0.1:9090` gebunden; Grafana an `127.0.0.1:3000`. Der Zugriff auf Grafana erfolgt über einen SSH-Tunnel und nicht über eine direkte Freigabe im Labornetzwerk.

## Sicherheit und Zugriffsgrenzen

| Dienst | Zugriff | Einschränkung |
|---|---|---|
| SSH | TCP 22 | Ed25519-Schlüsselauthentifizierung |
| Nginx | TCP 80 | Internes Labornetzwerk |
| Samba | TCP 139/445, UDP 137/138 | Auf das VMware-NAT-Subnetz beschränkt |
| Podinfo | TCP 8080 | An Server-IPv4 gebunden und durch persistente `DOCKER-USER`-Regel eingeschränkt |
| Prometheus | TCP 9090 | Nur Host-Loopback |
| Grafana | TCP 3000 | Nur Host-Loopback; SSH-Tunnel |
| Node Exporter | TCP 9100 | Internes Docker-Netzwerk; kein veröffentlichter Host-Port |

## Backup und Wiederherstellung

Die Backup-Skripte sichern ausgewählte Unternehmensdaten und Konfigurationspfade, darunter Samba, Nginx, SSH, UFW, Fail2ban und den Nordlicht-Datenbereich.

- Tägliches Backup: 02:00 UTC; Aufbewahrungsziel: 7 vollständige Sicherungen.
- Wöchentliches Backup: Sonntag um 03:00 UTC; Aufbewahrungsziel: 4 vollständige Sicherungen.
- systemd-Timer verwenden persistente Zeitplanung.
- Ein dateibasierter Wiederherstellungstest wurde erfolgreich durchgeführt.

**Einschränkung:** Die Backups liegen lokal auf demselben Server. Eine Offsite-Replikation und ein vollständiger Disaster-Recovery-Wiederaufbau wurden nicht implementiert. Das Verhalten bei Überschreitung der Aufbewahrungsgrenzen wurde nicht separat unter Last getestet.

## Tests und Validierung

Das Projekt wurde durch SSH-Authentifizierung, Firewall- und Dienstprüfungen, Windows-Samba-Zugriffstests, Tests verweigerter Abteilungszugriffe, Docker-Deployment-Prüfungen, Prometheus-Target- und Datenquellenprüfungen, Backup-Ausführung, dateibasierte Wiederherstellung, Neustarttests, Bash-Syntaxprüfung, Docker-Compose-Validierung und systemd-Unit-Validierung überprüft.

Der dokumentierte automatisierte Health-Check meldete **19 PASS · 0 WARN · 0 FAIL**. Diese Werte beschreiben den Zustand der Umgebung zum Zeitpunkt dieses Testlaufs.

## Repository-Struktur

```text
.
├── docker/
│   ├── monitoring/
│   └── podinfo/
├── docs/
│   ├── README.md
│   ├── architecture*.md
│   ├── backup-recovery*.md
│   ├── configuration-reference*.md
│   ├── cv-project-descriptions*.md
│   ├── infrastructure-architecture.md
│   ├── operations-maintenance*.md
│   ├── portfolio-summary*.md
│   ├── security*.md
│   ├── testing-report*.md
│   └── troubleshooting*.md
├── scripts/
├── systemd/
├── .env.example
├── .gitignore
├── README.md
└── README.de.md
```

## Dokumentation

Der [Dokumentationsindex](docs/README.md) enthält Links zu den deutschen und englischen Projektzusammenfassungen, zur Architektur, Sicherheit, Backup und Wiederherstellung, zu Tests, Betrieb, Fehlerbehebung, Konfigurationsreferenz und CV-Projektbeschreibungen.

Wichtige Dokumente:
- [Projektzusammenfassung](docs/portfolio-summary.de.md)
- [Infrastruktur-Architekturdiagramm](docs/infrastructure-architecture.md)
- [Sicherheitskonzept](docs/security.de.md)
- [Testbericht](docs/testing-report.de.md)
- [CV-Projektbeschreibungen](docs/cv-project-descriptions.de.md)

## Hinweise zur Bereitstellung

Das Repository enthält portable Vorlagen und nicht die privaten Konfigurationen des laufenden Servers. Vor einer Bereitstellung müssen Beispiel-Netzwerkwerte ersetzt und Pfade sowie Firewall-Regeln geprüft werden.

- Für Podinfo wird `.env.example` verwendet. Die Variable `NORDLICHT_SERVER_IP` wird in einer lokalen, nicht versionierten Datei `.env` gesetzt.
- Für den Docker-Firewall-Service muss `/etc/default/nordlicht-docker-firewall` aus der Beispieldatei erstellt und an Netzwerkschnittstelle sowie erlaubtes Subnetz angepasst werden.
- Grafana wird separat über den nativen systemd-Dienst `grafana-server` installiert und verwaltet.
- Zugangsdaten, private Schlüssel, aktive Umgebungsdateien und Backup-Archive dürfen nicht in Git eingecheckt werden.

## Umfang und Einschränkungen

Dies ist ein Portfolio-Laborprojekt mit einem einzelnen Server unter VMware Workstation und einem privaten NAT-Netzwerk. Es handelt sich nicht um eine redundante Mehrserver- oder produktive Hochverfügbarkeitsumgebung. Backups werden lokal gespeichert; der Wiederherstellungstest war dateibasiert und keine vollständige Disaster-Recovery-Übung. Der [Testbericht](docs/testing-report.de.md) beschreibt den tatsächlich überprüften Umfang.

## Verwandtes Projekt

Das ergänzende Cisco-Netzwerkprojekt ist hier verfügbar: [Nordlicht GmbH – Enterprise Network](https://github.com/HNDRX021/Nordlicht-GmbH-Enterprise-Network).
