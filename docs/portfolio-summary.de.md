# Portfolio-Zusammenfassung – Nordlicht GmbH Enterprise Linux Infrastructure

## Projektübersicht

Planung, Implementierung, Absicherung und Dokumentation einer Linux-Serverumgebung für ein kleines Unternehmen mit Ubuntu Server 26.04 LTS. Das Projekt demonstriert praktische Kenntnisse in der Linux-Systemadministration, Netzwerkdiensten, Rechteverwaltung, Containerbetrieb, Monitoring, Backup-Automatisierung und technischen Dokumentation.

## Umgebung und Technologien

- Ubuntu Server 26.04 LTS unter VMware Workstation
- OpenSSH mit Ed25519-Public-Key-Authentifizierung und gehärteter Serverkonfiguration
- UFW, Fail2ban und automatische Sicherheitsupdates
- Nginx als internes Unternehmensportal
- Samba-Abteilungsfreigaben mit gruppenbasierter Zugriffskontrolle und ACLs
- Docker Engine und Docker Compose
- Prometheus und Node Exporter zur Erfassung von Metriken
- Grafana OSS für Monitoring-Dashboards; Zugriff über einen SSH-Tunnel
- Rsync-Backup-Skripte mit täglichen und wöchentlichen systemd-Timern
- Bash-basierte Systemprüfung und systemd-Zeitplanung
- Git und GitHub; technische Dokumentation auf Deutsch und Englisch

## Durchgeführte Arbeiten

- Linux-Benutzer und Abteilungsgruppen angelegt sowie Berechtigungen nach dem Least-Privilege-Prinzip für HR-, Finance-, allgemeine, gemeinsame und Backup-Verzeichnisse eingerichtet.
- SSH-Administration mit Schlüsselauthentifizierung konfiguriert, Passwortanmeldung über SSH deaktiviert und direkten Root-Login gesperrt.
- Host-Firewall, Schutz vor SSH-Brute-Force-Angriffen und automatische Sicherheitsupdates eingerichtet.
- Internes Nginx-Portal und Samba-Freigaben bereitgestellt; Windows-Zugriffe und Abteilungsberechtigungen getestet.
- Containerisierte Dienste mit restriktiven Sicherheitseinstellungen und begrenzter Portfreigabe betrieben.
- Prometheus-Metrikabfragen und Grafana-Monitoring eingerichtet; Prometheus-Ziele und Datenquellenverbindung überprüft.
- Tägliche und wöchentliche Backups mit Aufbewahrungsregeln und Abschlussmarkierungen automatisiert; eine dateibasierte Wiederherstellung überprüft.
- Ein Bash-Systemprüfskript erstellt, das Dienste, Container, Speicherplatz, Arbeitsspeicher, Backups, Firewall und Prometheus über das systemd-Journal prüft.

## Überprüfung

- SSH-Schlüsselauthentifizierung vom Windows-Laptop erfolgreich getestet.
- Zugriff auf das interne Nginx-Unternehmensportal über den internen Hostnamen bestätigt.
- Samba-Anmeldung, Dateierstellung und verweigerte abteilungsübergreifende Zugriffe von Windows aus getestet.
- Laufende Docker-Container und HTTP-200-Antwort von Podinfo überprüft.
- Gesunde Prometheus-Ziele und erfolgreiche Datenabfrage durch Grafana bestätigt.
- Backup-Jobs ausgeführt sowie Abschlussmarkierungen und eine dateibasierte Wiederherstellung überprüft.
- Der automatisierte Systemcheck wurde beim dokumentierten Testlauf mit 19 PASS, 0 WARN und 0 FAIL erfolgreich abgeschlossen.

## Projekt-Repository

https://github.com/sudo-emoxin/nordlicht-infrastructure

## Umfang und Laborumgebung

Dies ist ein selbstständig durchgeführtes Portfolio-Laborprojekt und keine produktive Unternehmensinstallation. Es läuft auf einem einzelnen Ubuntu Server unter VMware Workstation in einem privaten NAT-Netzwerk. Architektur und Dokumentation beschreiben die tatsächlich implementierte Laborumgebung und stellen keine Mehrserver-Produktionsumgebung dar.
