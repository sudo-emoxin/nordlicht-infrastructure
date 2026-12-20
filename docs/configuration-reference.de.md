# Nordlicht GmbH – Konfigurationsreferenz

## 1. Zweck

Dieses Dokument bietet eine zentrale Übersicht über die wichtigsten Konfigurationsdateien, Automatisierungsskripte, systemd-Units und Speicherorte der Dienste innerhalb der Linux-Server-Infrastruktur der Nordlicht GmbH.

Es dient der Systemadministration, Fehlerbehebung, Wartung und zukünftigen Weiterentwicklung.

## 2. Systeminformationen

| Komponente | Konfiguration |
|---|---|
| Hostname | `nord-srv01` |
| Betriebssystem | Ubuntu Server 26.04.1 LTS |
| Architektur | x86-64 |
| Netzwerkschnittstelle | `ens33` |
| Netzwerkmodus | VMware NAT mit DHCP-Reservierung |
| Server-IPv4-Adresse | `192.0.2.10` |
| Hauptprojektverzeichnis | `/opt/nordlicht/` |
| Git-Repository | `/home/emoxin/nordlicht-infrastructure/` |

Die Serveradresse ist spezifisch für die Laborumgebung und muss bei einer Bereitstellung in einem anderen Netzwerk angepasst werden.

## 3. Projektverzeichnisstruktur

Die operativen Projektdateien sind folgendermaßen organisiert:

```text
/opt/nordlicht/
├── monitoring/
│   ├── compose.yaml
│   ├── prometheus/
│   │   └── prometheus.yml
│   └── data/
│       ├── grafana/
│       └── prometheus/
└── podinfo/
    └── compose.yaml
```

Das Git-Repository enthält portable Bereitstellungsbeispiele, Skripte, Dokumentationen und systemd-Unit-Dateien.

Laufzeitdaten und Monitoring-Datenbanken sind von der Versionsverwaltung ausgeschlossen.

## 4. Netzwerk- und Firewall-Konfiguration

| Komponente | Konfigurationspfad | Zweck |
|---|---|---|
| Netplan | `/etc/netplan/00-installer-config.yaml` | Konfiguration der Netzwerkschnittstelle |
| UFW | `/etc/ufw/` | Host-Firewall |
| Docker-Firewall-Dienst | `/etc/systemd/system/nordlicht-docker-firewall.service` | Einschränkung veröffentlichter Docker-Ports |
| Docker-Firewall-Umgebung | `/etc/default/nordlicht-docker-firewall` | Schnittstelle und erlaubtes Subnetz |
| Windows-Hosts-Datei | `C:\Windows\System32\drivers\etc\hosts` | Namensauflösung des internen Portals |

Die VMware-DHCP-Reservierung ist auf dem Laptop in der VMware-DHCP-Konfigurationsdatei eingerichtet.

Die Podinfo-Compose-Bereitstellung verwendet eine Umgebungsvariable für die IPv4-Adresse des Servers. Die tatsächliche Bereitstellungsumgebung muss `NORDLICHT_SERVER_IP` bereitstellen.

## 5. SSH-Konfiguration

| Datei | Zweck |
|---|---|
| `/etc/ssh/sshd_config` | Hauptkonfiguration des SSH-Daemons |
| `/etc/ssh/sshd_config.d/50-cloud-init.conf` | SSH-Einstellungen von Cloud-init |
| `/etc/ssh/sshd_config.d/99-nordlicht-hardening.conf` | SSH-Sicherheitseinstellungen von Nordlicht |
| `/home/emoxin/.ssh/authorized_keys` | Autorisierte öffentliche Schlüssel |

Wichtige effektive Einstellungen:

| Einstellung | Wert |
|---|---|
| PermitRootLogin | no |
| PubkeyAuthentication | yes |
| PasswordAuthentication | no |
| KbdInteractiveAuthentication | no |
| MaxAuthTries | 3 |
| X11Forwarding | no |
| AllowUsers | emoxin |

SSH-Konfiguration vor der Anwendung von Änderungen überprüfen:

```bash
sudo sshd -t
sudo sshd -T
```

## 6. Webserver-Konfiguration

| Komponente | Speicherort |
|---|---|
| Nginx-Site-Konfiguration | `/etc/nginx/sites-available/nordlicht` |
| Aktivierte Site | `/etc/nginx/sites-enabled/nordlicht` |
| Web-Stammverzeichnis | `/var/www/nordlicht/` |
| Zugriffsprotokoll | `/var/log/nginx/nordlicht_access.log` |
| Fehlerprotokoll | `/var/log/nginx/nordlicht_error.log` |

Nginx-Konfiguration überprüfen:

```bash
sudo nginx -t
```

Das interne Portal wird über HTTP auf TCP-Port 80 bereitgestellt.

## 7. Samba-Konfiguration

| Komponente | Speicherort |
|---|---|
| Hauptkonfiguration | `/etc/samba/smb.conf` |
| Sicherung der ursprünglichen Konfiguration | `/etc/samba/smb.conf.original` |
| HR-Freigabe | `/srv/nordlicht/departments/hr/` |
| Finance-Freigabe | `/srv/nordlicht/departments/finance/` |
| Allgemeines Verzeichnis | `/srv/nordlicht/departments/general/` |
| Gemeinsames Verzeichnis | `/srv/nordlicht/shared/` |

Samba-Konfiguration überprüfen:

```bash
sudo testparm -s
```

Der Abteilungszugriff wird über Linux-Gruppen und Samba-Freigabebeschränkungen gesteuert.

## 8. Backup-Konfiguration

| Komponente | Speicherort |
|---|---|
| Backup-Skript | `/usr/local/sbin/nordlicht/nordlicht-backup.sh` |
| Backup-Hauptverzeichnis | `/srv/nordlicht/backups/` |
| Tägliche Backups | `/srv/nordlicht/backups/daily/` |
| Wöchentliche Backups | `/srv/nordlicht/backups/weekly/` |
| Backup-Protokolle | `/srv/nordlicht/backups/logs/` |

Zugehörige systemd-Units:

- `/etc/systemd/system/nordlicht-backup-daily.service`
- `/etc/systemd/system/nordlicht-backup-daily.timer`
- `/etc/systemd/system/nordlicht-backup-weekly.service`
- `/etc/systemd/system/nordlicht-backup-weekly.timer`

## 9. Sicherheitskonfiguration

| Komponente | Konfigurationspfad |
|---|---|
| UFW | `/etc/ufw/` |
| Fail2ban-SSH-Jail | `/etc/fail2ban/jail.d/nordlicht-sshd.local` |
| Automatischer Update-Zeitplan | `/etc/apt/apt.conf.d/20auto-upgrades` |
| Automatische Update-Richtlinie | `/etc/apt/apt.conf.d/50unattended-upgrades` |
| SSH-Härtung | `/etc/ssh/sshd_config.d/99-nordlicht-hardening.conf` |

Fail2ban-Konfiguration überprüfen:

```bash
sudo fail2ban-client -t
```

## 10. Docker-Konfiguration

### Podinfo

| Komponente | Speicherort |
|---|---|
| Compose-Datei | `/opt/nordlicht/podinfo/compose.yaml` |
| Containername | `nordlicht-podinfo` |
| Interner Container-Port | `9898` |
| Veröffentlichter Host-Port | `8080` |

Der veröffentlichte Port ist an die konfigurierte IPv4-Adresse des Servers gebunden.

### Monitoring-Stack

| Komponente | Speicherort |
|---|---|
| Compose-Datei | `/opt/nordlicht/monitoring/compose.yaml` |
| Prometheus-Konfiguration | `/opt/nordlicht/monitoring/prometheus/prometheus.yml` |
| Prometheus-Daten | `/opt/nordlicht/monitoring/data/prometheus/` |
| Grafana-Datenverzeichnis | `/opt/nordlicht/monitoring/data/grafana/` |
| Prometheus-Host-Port | `127.0.0.1:9090` |
| Grafana-Host-Port | `127.0.0.1:3000` |
| Node-Exporter-Container-Port | `9100` |

Prometheus und Grafana sind ausschließlich für lokale Verbindungen freigegeben.

## 11. Automatisierungsskripte

| Skript | Speicherort | Zweck |
|---|---|---|
| Backup | `/usr/local/sbin/nordlicht/nordlicht-backup.sh` | Tägliche und wöchentliche Backups |
| Health Check | `/usr/local/sbin/nordlicht/nordlicht-health-check.sh` | Überprüfung des Infrastrukturzustands |

Zugehörige systemd-Units für den Health Check:

- `/etc/systemd/system/nordlicht-health-check.service`
- `/etc/systemd/system/nordlicht-health-check.timer`

## 12. Referenz der Diensteverwaltung

| Dienst | systemd-Unit | Zweck |
|---|---|---|
| SSH | `ssh.service` | Remote-Administration |
| Nginx | `nginx.service` | Internes Webportal |
| Samba | `smbd.service` | Dateifreigabe |
| Docker | `docker.service` | Container-Laufzeitumgebung |
| Fail2ban | `fail2ban.service` | Schutz vor SSH-Angriffen |
| Grafana | `grafana-server.service` | Monitoring-Dashboards |
| Tägliches Backup | `nordlicht-backup-daily.timer` | Geplantes tägliches Backup |
| Wöchentliches Backup | `nordlicht-backup-weekly.timer` | Geplantes wöchentliches Backup |
| Health Check | `nordlicht-health-check.timer` | Geplante Zustandsprüfung |
| Docker-Firewall | `nordlicht-docker-firewall.service` | Persistente Docker-Firewallregel |

## 13. Sensible Konfigurationen und Versionsverwaltung

Folgende Daten dürfen nicht in das Git-Repository aufgenommen werden:

- Private SSH-Host-Schlüssel
- Benutzerpasswörter und Zugangsdaten
- Samba-Passwortdatenbank
- Backup-Inhalte
- Monitoring-Laufzeitdaten
- Umgebungsdateien mit tatsächlichen Bereitstellungswerten
- Private Zertifikate und Schlüssel

Das Repository enthält Beispielkonfigurationsdateien für umgebungsspezifische Einstellungen.

## 14. Fazit

Diese Referenz bietet eine zentrale Übersicht über die Konfigurationsdateien, Speicherorte der Dienste, Skripte und betrieblichen Komponenten der Infrastruktur.

Sie unterstützt eine einheitliche Administration und erleichtert die Überprüfung, Wartung und Erweiterung des Projekts.
