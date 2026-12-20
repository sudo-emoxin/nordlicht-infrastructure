# Nordlicht GmbH – Infrastructure Architecture

This diagram documents the implemented lab architecture. It distinguishes services reachable from the laptop from services bound to localhost or the internal Docker network.

## Architecture diagram

```mermaid
flowchart TB
    LAPTOP["Windows 10 Laptop<br/>Web browser · File Explorer · PowerShell"]
    NAT["VMware NAT Network<br/>192.168.196.0/24"]
    SERVER["Ubuntu Server 26.04 LTS<br/>nord-srv01 · 192.168.196.131"]

    LAPTOP -->|"SSH 22 · Ed25519 key"| SERVER
    LAPTOP -->|"HTTP 80 · TCP"| NGINX
    LAPTOP -->|"SMB 139/445 TCP<br/>137/138 UDP · subnet restricted"| SAMBA
    LAPTOP --> NAT
    NAT --> SERVER

    subgraph HOST["Ubuntu Server – Host Services"]
        SSH["OpenSSH<br/>Key authentication only"]
        UFW["UFW Firewall<br/>Default deny incoming"]
        F2B["Fail2ban<br/>SSH jail"]
        NGINX["Nginx<br/>Internal company portal"]
        SAMBA["Samba<br/>HR · Finance · General · Shared"]
        GRAFANA["Grafana OSS<br/>127.0.0.1:3000"]
        BACKUP["Rsync Backup<br/>Daily + weekly systemd timers"]
        HEALTH["Health Check<br/>Daily systemd timer"]
    end

    SERVER --- SSH
    SERVER --- UFW
    SERVER --- F2B
    SERVER --- NGINX
    SERVER --- SAMBA
    SERVER --- GRAFANA
    SERVER --- BACKUP
    SERVER --- HEALTH

    LAPTOP -.->|"SSH tunnel<br/>localhost:3000 → server 127.0.0.1:3000"| GRAFANA

    subgraph DOCKER["Docker Engine – Isolated Container Network"]
        PODINFO["Podinfo<br/>Host TCP 8080 → container 9898"]
        PROM["Prometheus<br/>Host 127.0.0.1:9090"]
        NODE["Node Exporter<br/>Container TCP 9100"]
        PROM -->|"Scrapes metrics"| NODE
        PROM -->|"Self-scrape"| PROM
    end

    SERVER --- DOCKER
    LAPTOP -->|"TCP 8080 · NAT subnet only"| PODINFO
    GRAFANA -->|"Prometheus data source<br/>127.0.0.1:9090"| PROM

    UFW -.->|"Host firewall"| SSH
    UFW -.->|"Host firewall"| NGINX
    UFW -.->|"Host firewall"| SAMBA
    DOCKER -.->|"DOCKER-USER iptables rule<br/>Restricts published 8080"| PODINFO

    classDef host fill:#20242b,stroke:#8b949e,color:#f2f2f2
    classDef secure fill:#3a2020,stroke:#e50914,color:#f2f2f2
    classDef container fill:#172b3a,stroke:#58a6ff,color:#f2f2f2
    class LAPTOP,NAT,SERVER host
    class SSH,UFW,F2B secure
    class PODINFO,PROM,NODE container
```

## Access and security boundaries

| Component | Access path | Exposure |
|---|---|---|
| SSH | Laptop → server TCP 22 | Ed25519 key authentication; password login disabled |
| Nginx portal | Laptop → server TCP 80 | Available on the lab network |
| Samba | Laptop → server TCP 139/445; UDP 137/138 | Restricted to the VMware NAT subnet |
| Podinfo | Laptop → server TCP 8080 | Bound to the server IPv4 address and restricted by a persistent `DOCKER-USER` rule |
| Grafana | SSH tunnel → server `127.0.0.1:3000` | Host loopback only; not directly exposed to the LAN |
| Prometheus | Grafana → server `127.0.0.1:9090` | Host loopback only |
| Node Exporter | Prometheus → container TCP 9100 | Internal Docker network; no published host port |

## Operations

- Daily backup: 02:00 UTC.
- Weekly backup: Sunday at 03:00 UTC.
- Daily health check: 02:30 UTC.
- Backups are stored locally under `/srv/nordlicht/backups/` with root-only directory permissions.
- UFW denies unsolicited inbound traffic by default. Fail2ban protects SSH, and unattended upgrades apply security updates.

## Hinweise (Deutsch)

Die Grafik zeigt die tatsächlich implementierte Laborumgebung. Grafana und Prometheus sind ausschließlich an Loopback-Adressen gebunden. Der Zugriff auf Grafana erfolgt über einen SSH-Tunnel. Samba ist auf das VMware-NAT-Subnetz beschränkt. Der veröffentlichte Podinfo-Port wird zusätzlich durch eine persistente Regel in `DOCKER-USER` eingeschränkt.

Die Backup-Zeitpläne verwenden UTC: tägliche Sicherung um 02:00 Uhr, wöchentliche Sicherung sonntags um 03:00 Uhr und tägliche Integritätsprüfung um 02:30 Uhr.
