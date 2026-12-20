# Nordlicht GmbH – Enterprise Linux Server Infrastructure

A self-directed portfolio lab demonstrating the design, deployment, hardening, operation, and documentation of a small-business Linux server environment.

**Target role:** Fachinformatiker für Systemintegration (Ausbildung)  
**Platform:** Ubuntu Server 26.04 LTS · VMware Workstation · x86-64  
**Repository language:** English and German documentation

[German README](README.de.md) · [Documentation index](docs/README.md) · [Portfolio summary](docs/portfolio-summary.md) · [CV project descriptions (English)](docs/cv-project-descriptions.md) · [CV-Projektbeschreibungen (Deutsch)](docs/cv-project-descriptions.de.md)

## Project overview

The simulated Nordlicht GmbH environment provides internal network and infrastructure services. The project focuses on practical system administration, access control, network services, security hardening, backup automation, containers, monitoring, and operational documentation.

### Technology stack

| Area | Technologies |
|---|---|
| Server OS | Ubuntu Server 26.04 LTS |
| Virtualization | VMware Workstation |
| Remote administration | OpenSSH, Ed25519 |
| Security | UFW, Fail2ban, unattended-upgrades, Linux permissions, ACLs |
| Web service | Nginx |
| File service | Samba |
| Backup | Rsync, Bash, systemd timers |
| Containers | Docker Engine, Docker Compose |
| Monitoring | Prometheus, Node Exporter, Grafana OSS |
| Automation | Bash, systemd |
| Version control | Git, GitHub |

## Implemented capabilities

- Created departmental users and groups with least-privilege access to HR, Finance, General, Shared, and backup directories.
- Hardened SSH: Ed25519 key authentication, password authentication disabled, root login disabled, and restricted allowed users.
- Configured UFW with default-deny inbound policy, Fail2ban SSH protection, and automatic security updates.
- Deployed an internal Nginx company portal.
- Deployed Samba departmental shares and tested Windows client authentication, file creation, and denied cross-department access.
- Deployed Podinfo, Prometheus, and Node Exporter using Docker Compose and applied container hardening controls.
- Installed Grafana natively and bound its web interface to localhost; administration access uses an SSH tunnel.
- Automated daily and weekly local backups with logging, completion markers, locking, and retention handling.
- Implemented a Bash health check scheduled by systemd; the recorded run completed with 19 PASS, 0 WARN, and 0 FAIL.
- Produced technical documentation in English and German.

## Monitoring

Prometheus collects host metrics from Node Exporter and monitors its own endpoint. Grafana uses Prometheus as its data source. The dashboard is configured with six panels:

1. CPU usage
2. RAM usage
3. Root filesystem usage
4. Network receive traffic
5. Network transmit traffic
6. System uptime

Prometheus is bound to `127.0.0.1:9090`; Grafana is bound to `127.0.0.1:3000`. Grafana is accessed through an SSH tunnel rather than being exposed directly to the lab network.

## Security and access boundaries

| Service | Access | Boundary |
|---|---|---|
| SSH | TCP 22 | Ed25519 key authentication |
| Nginx | TCP 80 | Internal lab network |
| Samba | TCP 139/445, UDP 137/138 | Restricted to VMware NAT subnet |
| Podinfo | TCP 8080 | Bound to server IPv4 and restricted with a persistent `DOCKER-USER` rule |
| Prometheus | TCP 9090 | Host loopback only |
| Grafana | TCP 3000 | Host loopback only; SSH tunnel |
| Node Exporter | TCP 9100 | Internal Docker network; no host port published |

## Backup and recovery

The backup scripts protect selected company data and configuration paths, including Samba, Nginx, SSH, UFW, Fail2ban, and the Nordlicht data tree.

- Daily backup: 02:00 UTC; retention target: 7 complete backups.
- Weekly backup: Sunday 03:00 UTC; retention target: 4 complete backups.
- systemd timers use persistent scheduling.
- A file-level restore test was completed successfully.

**Scope limitation:** Backups are stored locally on the same server. Off-site replication and a full disaster-recovery rebuild were not implemented. Retention overflow behavior was not separately stress-tested.

## Validation

The project was verified through SSH authentication, firewall and service checks, Windows-to-Samba access tests, departmental access-denial tests, Docker deployment checks, Prometheus target and datasource checks, backup execution, file-level restore testing, reboot checks, Bash syntax validation, Docker Compose validation, and systemd unit validation.

The recorded automated health-check run reported **19 PASS · 0 WARN · 0 FAIL**. These results describe the environment at the time of that run.

## Repository structure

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

## Documentation

Start with the [documentation index](docs/README.md). It links to the English and German project summaries, architecture, security, backup and recovery, testing, operations, troubleshooting, configuration reference, and CV descriptions.

Key documents:
- [Portfolio summary](docs/portfolio-summary.md)
- [Infrastructure architecture diagram](docs/infrastructure-architecture.md)
- [Security design](docs/security.md)
- [Testing report](docs/testing-report.md)
- [German CV project descriptions](docs/cv-project-descriptions.de.md)

## Deployment notes

The repository contains portable examples, not the live server's private configuration. Before deployment, replace example network values and review all paths and firewall settings.

- Podinfo uses `.env.example`; set `NORDLICHT_SERVER_IP` in a local, untracked `.env`.
- The Docker firewall service requires `/etc/default/nordlicht-docker-firewall` to be created from the example and adjusted to the target interface and allowed subnet.
- Grafana is installed and managed separately through the native `grafana-server` systemd service.
- Do not commit credentials, private keys, live environment files, or backup archives.

## Scope and limitations

This is a single-server portfolio lab on VMware Workstation with a private NAT network. It is not a redundant, multi-server, or production high-availability deployment. Backups are local, and the restore test was file-level rather than a full disaster-recovery exercise. See the [testing report](docs/testing-report.md) for the documented verification scope.

## Related project

The companion Cisco networking portfolio project is available at [Nordlicht GmbH – Enterprise Network](https://github.com/HNDRX021/Nordlicht-GmbH-Enterprise-Network).
