# Nordlicht GmbH – Sicherheitsrichtlinien

## 1. Zweck

Dieses Dokument beschreibt die in der Linux-Infrastruktur der Nordlicht GmbH implementierten Sicherheitsmaßnahmen.

Ziel ist es, unbefugte Zugriffe zu verhindern, Unternehmensdaten zu schützen, die Netzwerkexposition zu begrenzen und die Zuverlässigkeit des Systembetriebs zu verbessern.

## 2. Zugriffskontrolle

### Benutzer- und Gruppenverwaltung

Die Zugriffsrechte sind entsprechend den Unternehmensabteilungen organisiert.

| Benutzerkonto | Gruppe | Zugriffsrechte |
|---|---|---|
| emoxin | sudo, it-admins | Systemadministration |
| hr-user | hr, nordlicht-shared | Personalabteilung und gemeinsame Ressourcen |
| finance-user | finance, nordlicht-shared | Finanzabteilung und gemeinsame Ressourcen |
| employee-user | employees, nordlicht-shared | Allgemeine Ressourcen und gemeinsame Ressourcen |

Die Testkonten der Abteilungen besitzen keine sudo-Berechtigungen.

### Dateiberechtigungen

Die Abteilungsverzeichnisse verwenden restriktive Berechtigungen und das SetGID-Bit.

| Verzeichnis | Eigentümer | Gruppe | Berechtigungen |
|---|---|---|---|
| /srv/nordlicht/departments/hr | root | hr | 2770 |
| /srv/nordlicht/departments/finance | root | finance | 2770 |
| /srv/nordlicht/departments/general | root | employees | 2770 |
| /srv/nordlicht/shared | root | nordlicht-shared | 2770 |
| /srv/nordlicht/backups | root | root | 700 |

Das gemeinsame Verzeichnis verwendet Standard-ACLs, um die Zusammenarbeit zu ermöglichen.

Das Backup-Verzeichnis ist ausschließlich für root zugänglich.

## 3. SSH-Sicherheit

OpenSSH ist mit folgenden Sicherheitsmaßnahmen konfiguriert:

- Root-Login deaktiviert
- Authentifizierung mit öffentlichen Schlüsseln aktiviert
- Passwortbasierte Authentifizierung deaktiviert
- Tastaturinteraktive Authentifizierung deaktiviert
- Maximale Anzahl der Authentifizierungsversuche auf drei begrenzt
- X11-Weiterleitung deaktiviert
- SSH-Zugriff auf das autorisierte Konto `emoxin` beschränkt

Die SSH-Konfiguration wird vor dem Neuladen des Dienstes überprüft.

## 4. Firewall-Richtlinien

UFW ist mit folgenden Standardregeln aktiviert:

- Eingehender Datenverkehr: blockieren
- Ausgehender Datenverkehr: erlauben
- Weitergeleiteter Datenverkehr: blockieren

Erlaubte Dienste:

| Dienst | Port | Zugriff |
|---|---|---|
| SSH | TCP 22 | Administration |
| HTTP | TCP 80 | Webportal |
| Samba | TCP 139 und 445, UDP 137-138 | Nur erlaubtes Subnetz |

Der über Docker veröffentlichte Anwendungsverkehr wird zusätzlich über die `DOCKER-USER`-Chain eingeschränkt.

Die Podinfo-Anwendung ist an die konfigurierte IPv4-Adresse des Servers gebunden. Ihr Netzwerkzugriff ist auf das vorgesehene Netzwerk beschränkt.

Prometheus und Grafana sind ausschließlich an localhost gebunden. Der Zugriff auf Grafana erfolgt über SSH-Portweiterleitung.

## 5. Schutz vor unbefugten Zugriffen

Fail2ban schützt den SSH-Dienst.

Konfiguration des SSH-Jails:

| Einstellung | Wert |
|---|---|
| Maximale Fehlversuche | 3 |
| Beobachtungszeitraum | 10 Minuten |
| Sperrzeit | 1 Stunde |

Die Konfiguration wird überprüft und der Fail2ban-Dienst ist aktiviert.

## 6. Automatische Sicherheitsupdates

Unattended Upgrades ist aktiviert.

Die Konfiguration erlaubt automatische Updates aus den eingerichteten Ubuntu-Sicherheitsrepositorys.

Ein automatischer Systemneustart ist in dieser Projektkonfiguration nicht aktiviert.

## 7. Samba-Sicherheit

Samba ist mit folgenden Einschränkungen konfiguriert:

- Gastzugriff deaktiviert
- Benutzerauthentifizierung erforderlich
- Mindestprotokoll SMB2
- Abteilungsfreigaben auf die jeweiligen Linux-Gruppen beschränkt
- Gemeinsame Ressourcen auf Mitglieder der Gruppe `nordlicht-shared` beschränkt

Tests mit Windows-Clients bestätigten sowohl erlaubte Zugriffe als auch die Ablehnung unzulässiger abteilungsübergreifender Zugriffe.

## 8. Docker-Container-Sicherheit

Zu den Sicherheitsmaßnahmen für Container gehören:

- Schreibgeschütztes Root-Dateisystem, sofern anwendbar
- Alle Linux-Capabilities entfernt
- `no-new-privileges` aktiviert
- Explizite Portbindung
- Eingeschränkter Netzwerkzugriff auf Anwendungen

Monitoring-Dienste sind nicht direkt im externen Netzwerk erreichbar.

## 9. Backup-Sicherheit

Die Backup-Verzeichnisse gehören root und verwenden restriktive Berechtigungen.

Der Backup-Prozess umfasst auch SSH-Konfigurationsdateien, die sensible Host-Schlüssel enthalten können.

Daher gelten folgende Regeln:

- Backup-Archive dürfen nicht in das Git-Repository aufgenommen werden.
- Der Zugriff auf Backup-Speicher muss eingeschränkt sein.
- Private Schlüssel und Zugangsdaten dürfen niemals veröffentlicht werden.
- Bei Wiederherstellungen müssen die ursprünglichen Dateiberechtigungen und Eigentümer berücksichtigt werden.

## 10. Sicherheitsüberprüfung

Folgende Sicherheitsmaßnahmen wurden praktisch getestet:

- SSH-Anmeldung mit Schlüsselauthentifizierung
- Ablehnung nicht autorisierter SSH-Authentifizierungsmethoden
- Aktivierung der UFW-Firewall und anschließende Überprüfung der Verbindung
- Abteilungsspezifische Dateizugriffe
- Samba-Authentifizierung und Zugriffsbeschränkungen
- Erreichbarkeit der Docker-Anwendung
- Netzwerkexposition der Monitoring-Schnittstellen
- Wiederherstellung der Dienste nach einem Serverneustart

## 11. Umfang und Einschränkungen

Dieses Projekt demonstriert praktische Sicherheitsmaßnahmen in einer Laborumgebung mit einem einzelnen Server.

Es umfasst keine dedizierte SIEM-Plattform, keine zentrale Identitätsverwaltung, keine unternehmensweite Zertifikatsinfrastruktur und keine externe Sicherheitsüberwachung.

Vor einem produktiven Einsatz müssen die Sicherheitseinstellungen überprüft und an die jeweilige Umgebung angepasst werden.
