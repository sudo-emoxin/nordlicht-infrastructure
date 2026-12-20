# Nordlicht GmbH – Fehlerbehebung

## 1. Zweck

Dieses Dokument beschreibt Fehlerbehebungsverfahren und relevante Probleme, die während der Implementierung der Linux-Infrastruktur der Nordlicht GmbH aufgetreten sind.

Der Schwerpunkt liegt auf praktischer Diagnose, Ursachenanalyse, Korrekturmaßnahmen und anschließender Überprüfung.

## 2. Zugriff auf die Docker-Hub-Registry verweigert

### Symptome

Das Herunterladen von Docker-Images aus Docker Hub schlug mit folgender Meldung fehl:

```text id="j9k1w7"
403 Forbidden
RBAC: access denied
```

Das Problem betraf sowohl `registry-1.docker.io` als auch `auth.docker.io`.

### Diagnose

Die Registry-Endpunkte wurden unabhängig voneinander mit `curl` getestet.

Der Server erhielt HTTP-403-Antworten von Docker Hub, während der Endpunkt der GitHub Container Registry erreichbar war.

### Lösung

Die benötigten Container-Images wurden aus alternativen Registries bezogen:

- Podinfo aus der GitHub Container Registry (GHCR)
- Prometheus aus der GitHub Container Registry (GHCR)
- Node Exporter von Quay.io

Die Funktionsfähigkeit von Docker Engine und Compose wurde unabhängig vom Docker-Hub-Zugriff überprüft.

### Überprüfung

Die Images wurden erfolgreich heruntergeladen, die Container gestartet und der Podinfo-HTTP-Endpunkt lieferte HTTP 200.

## 3. Von Docker veröffentlichte Ports und UFW

### Symptome

Die Podinfo-Anwendung war vom Laptop aus erreichbar, obwohl keine entsprechende UFW-Regel für Port 8080 eingerichtet worden war.

### Diagnose

Die von Docker verwalteten iptables-Regeln wurden untersucht.

Die Analyse zeigte, dass Docker beim Veröffentlichen von Container-Ports die Paketweiterleitung und NAT-Regeln verändert. Veröffentlichte Container-Ports müssen daher zusätzlich berücksichtigt werden und unterliegen nicht automatisch denselben Regeln wie gewöhnliche eingehende UFW-Verbindungen.

### Lösung

Eine restriktive Regel wurde in der `DOCKER-USER`-Chain eingerichtet.

Diese Regel beschränkt den Datenverkehr auf das konfigurierte VMware-NAT-Subnetz und den veröffentlichten Podinfo-Port.

Ein systemd-Dienst wurde erstellt, um die Firewall-Regel nach dem Start von Docker wiederherzustellen.

### Überprüfung

Die Regel war auch nach einem Serverneustart vorhanden. Der autorisierte Laptop konnte weiterhin auf Podinfo zugreifen.

## 4. Docker-IPv6-Exposition

### Symptome

Die Docker-Portprüfung zeigte, dass der veröffentlichte Port sowohl an IPv4- als auch an IPv6-Wildcard-Adressen gebunden war.

### Diagnose

Die IPv4-Firewallregel bot keine entsprechende Einschränkung für IPv6.

Die Docker-Portzuordnung wurde mit folgendem Befehl überprüft:

```bash id="4b1z2p"
sudo docker port nordlicht-podinfo
```

### Lösung

Die Portzuordnung in der Compose-Datei wurde so geändert, dass sie ausdrücklich an die IPv4-Adresse des Servers gebunden ist und nicht an alle Schnittstellen.

### Überprüfung

Docker zeigte anschließend die explizite IPv4-Bindung an. Der Laptop konnte die Anwendung erfolgreich über das vorgesehene Netzwerk erreichen.

## 5. SSH-Zugriff nach Firewall-Änderungen

### Risiko

Die Aktivierung oder Änderung einer Firewall kann die Remote-Administration unterbrechen, wenn SSH-Verkehr nicht ausdrücklich erlaubt ist.

### Lösung

Vor der Aktivierung von UFW wurde eine OpenSSH-Firewallregel hinzugefügt.

Anschließend wurde die Firewall aktiviert und eine neue SSH-Verbindung vom Laptop getestet.

### Überprüfung

Der SSH-Zugriff mit Schlüsselauthentifizierung blieb sowohl nach der Firewall-Aktivierung als auch nach einem späteren Serverneustart verfügbar.

## 6. Grafana-Remotezugriff

### Anforderung

Grafana sollte für administrative Zwecke erreichbar sein, ohne seine Weboberfläche direkt im Netzwerk bereitzustellen.

### Lösung

Grafana wurde so konfiguriert, dass es ausschließlich auf `127.0.0.1` lauscht.

Vom Laptop aus wurde ein lokaler SSH-Portweiterleitungstunnel eingerichtet:

```powershell id="0pwk6n"
ssh -N -L 3000:127.0.0.1:3000 -i "$env:USERPROFILE\.ssh\nordlicht_ed25519" YOUR_SSH_USER@192.0.2.10
```

Anschließend wurde Grafana über folgende Adresse aufgerufen:

```text id="2kg4v8"
http://localhost:3000
```

### Überprüfung

Die Grafana-Anmeldeseite und die Prometheus-Datenquelle waren über den SSH-Tunnel erreichbar.

## 7. Stabilität der Server-IP-Adresse

### Anforderung

Die Serveradresse musste stabil bleiben, da sie für SSH, die Windows-Hosts-Datei, die Docker-Portbindung und den Monitoring-Zugriff verwendet wurde.

### Diagnose

Der Server erhielt seine IP-Adresse zunächst dynamisch über DHCP aus dem VMware-NAT-Netzwerk.

### Lösung

In der VMware-DHCP-Konfiguration wurde anhand der MAC-Adresse des Netzwerkadapters eine DHCP-Reservierung eingerichtet.

Der DHCP-Dienst wurde neu gestartet und der Server erneuerte seine DHCP-Lease.

### Überprüfung

Nach einem vollständigen Neustart behielt der Server seine reservierte Laboradresse. Die SSH-Verbindung konnte anschließend erfolgreich wiederhergestellt werden. Die hier angezeigte Adresse ist ein Platzhalter für die öffentliche Dokumentation.

## 8. Überprüfung von Diensten und System

Bei der Untersuchung eines Dienstproblems können folgende Befehle verwendet werden.

Dienststatus überprüfen:

```bash id="g4k9d2"
sudo systemctl status SERVICE_NAME
```

Dienstprotokolle anzeigen:

```bash id="y8p3m1"
sudo journalctl -u SERVICE_NAME -n 100
```

Fehlgeschlagene systemd-Units anzeigen:

```bash id="u6k2q9"
systemctl --failed
```

Lauschende Ports überprüfen:

```bash id="t5v8n3"
sudo ss -tulpn
```

Dateisystemkapazität überprüfen:

```bash id="c3j7m4"
df -h
```

Docker-Container anzeigen:

```bash id="r9w2f6"
sudo docker ps -a
```

Eine Docker-Compose-Konfiguration validieren:

```bash id="m4x8p2"
sudo docker compose -f COMPOSE_FILE config
```

Platzhalter müssen durch die entsprechenden Dienst- oder Dateinamen ersetzt werden.

## 9. Grundsätze der Fehlerbehebung

Während des Projekts wurden folgende Vorgehensweisen angewendet:

1. Das Problem reproduzieren, bevor Änderungen vorgenommen werden.
2. Befehlsausgaben und relevante Protokolle erfassen.
3. Den betroffenen Dienst oder die betroffene Netzwerkschicht identifizieren.
4. Nur die Konfiguration ändern, die zur Behebung der Ursache erforderlich ist.
5. Die Konfigurationssyntax vor der Anwendung überprüfen.
6. Dienste bei Bedarf neu starten oder neu laden.
7. Die ursprüngliche Funktionalität nach der Korrektur erneut testen.
8. Problem, Ursache, Lösung und Überprüfung dokumentieren.

## 10. Fazit

Im Projekt wurden praktische Fehlerbehebungsmaßnahmen in den Bereichen Docker-Netzwerk, Registry-Zugriff, Firewall-Verhalten, SSH-Administration, Grafana-Zugriff und DHCP-Konfiguration durchgeführt.

Jedes dokumentierte Problem wurde mithilfe von Kommandozeilen-Diagnosen untersucht und anschließend durch einen Funktionstest überprüft.

Dieses Vorgehen demonstriert strukturiertes Linux-Troubleshooting und praktische Problemlösung im IT-Betrieb.
