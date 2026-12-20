# Nordlicht GmbH – Enterprise Linux Server Infrastructure

A practical enterprise-style Linux infrastructure project designed and implemented for a simulated small-to-medium-sized company.

This project demonstrates practical Linux system administration, network services, access control, security hardening, backup automation, containerization, monitoring, and infrastructure documentation.

## Project Objectives

The goal is to design, deploy, secure, and maintain a reliable Linux server environment that reflects common responsibilities of an IT System Administrator.

Key objectives:

- Linux server administration
- Department-based users, groups, and permissions
- Secure remote administration through SSH
- Firewall configuration and intrusion prevention
- Internal company web portal
- Department-based file sharing
- Automated backups and recovery testing
- Container deployment and security
- Infrastructure monitoring and health checks
- Technical documentation and version control

## Infrastructure Overview

The environment is based on Ubuntu Server and provides services for a simulated company network.

### Core Platform

| Component | Implementation |
|---|---|
| Operating System | Ubuntu Server 26.04 LTS |
| Architecture | x86-64 |
| Remote Administration | OpenSSH |
| Firewall | UFW |
| Intrusion Prevention | Fail2ban |
| Web Server | Nginx |
| File Server | Samba |
| Backup | Rsync, Bash, systemd timers |
| Container Platform | Docker Engine |
| Container Orchestration | Docker Compose |
| Monitoring | Prometheus, Node Exporter, Grafana |
| Automation | Bash, systemd |
| Version Control | Git |

### Infrastructure Services

| Service | Purpose |
|---|---|
| SSH | Secure remote administration |
| Nginx | Internal company portal |
| Samba | Department and shared file access |
| Podinfo | Container deployment test application |
| Node Exporter | Linux host metrics |
| Prometheus | Metrics collection and storage |
| Grafana | Infrastructure monitoring dashboards |
| Backup Automation | Scheduled configuration and data backups |
| Health Checks | Automated infrastructure status checks |

Grafana is installed directly on Ubuntu Server. Prometheus and Node Exporter run as Docker containers.

## Security Implementation

Security controls implemented in the environment include:

- SSH public-key authentication
- Root SSH login disabled
- Password-based SSH authentication disabled
- Restricted SSH user access
- UFW default-deny incoming policy
- Fail2ban SSH protection
- Automatic security updates
- Department-specific Linux groups
- Restricted directory permissions
- Default ACLs for shared resources
- Samba guest access disabled
- SMB2 minimum protocol
- Docker containers configured with read-only filesystems where applicable
- Dropped Linux capabilities
- `no-new-privileges` security option
- Monitoring interfaces restricted to localhost
- Docker application access restricted to the intended network through a dedicated firewall rule

## Backup and Recovery

The backup system uses Bash and Rsync to protect selected infrastructure data and configuration directories.

Features:

- Daily backups
- Weekly backups
- Timestamped backup directories
- Backup completion markers
- Logging
- Concurrent execution protection using `flock`
- Retention policies
- Automated scheduling through systemd timers
- File-level restore verification

The backup process excludes its own backup directory to prevent recursive backups.

Backups contain sensitive system configuration and must remain outside the public Git repository.

The implementation uses local backups. Off-site replication and a complete disaster recovery test are outside the current project scope.

## Monitoring and Health Checks

Prometheus collects metrics from Node Exporter and its own monitoring endpoint.

Grafana provides a dashboard for infrastructure visibility.

The monitoring design includes:

- CPU utilization
- Memory utilization
- Root filesystem usage
- Network receive traffic
- Network transmit traffic
- System uptime

A Bash health-check script verifies:

- Critical system services
- Docker container status
- Disk usage
- Memory usage
- Backup availability
- Firewall status
- Prometheus health

Health-check results are recorded in the systemd journal.

## Repository Structure

```text
nordlicht-infrastructure/
├── docker/
│   ├── monitoring/
│   │   ├── compose.yaml
│   │   └── prometheus/
│   │       └── prometheus.yml
│   └── podinfo/
│       └── compose.yaml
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
├── scripts/
│   ├── nordlicht-backup.sh
│   └── nordlicht-health-check.sh
├── systemd/
│   ├── nordlicht-backup-daily.service
│   ├── nordlicht-backup-daily.timer
│   ├── nordlicht-backup-weekly.service
│   ├── nordlicht-backup-weekly.timer
│   ├── nordlicht-docker-firewall.service
│   ├── nordlicht-docker-firewall.env.example
│   ├── nordlicht-health-check.service
│   └── nordlicht-health-check.timer
├── .env.example
├── .gitignore
├── README.md
└── README.de.md
```

## Configuration and Deployment

Environment-specific values are intentionally kept outside the repository.

### Podinfo

1. Copy `.env.example` to `.env`.
2. Set `NORDLICHT_SERVER_IP` to the server's actual IPv4 address.
3. Validate and deploy:

```bash
docker compose --env-file .env -f docker/podinfo/compose.yaml config
docker compose --env-file .env -f docker/podinfo/compose.yaml up -d
```

### Docker Firewall

1. Create `/etc/default/nordlicht-docker-firewall` using the example file in `systemd/`.
2. Set the actual network interface and permitted subnet.
3. Install the systemd service:

```bash
sudo install -m 644 systemd/nordlicht-docker-firewall.service \
  /etc/systemd/system/nordlicht-docker-firewall.service

sudo systemctl daemon-reload
sudo systemctl enable --now nordlicht-docker-firewall.service
```

Review all example values and deployment settings before use.

The monitoring Compose configuration and Prometheus configuration are located under `docker/monitoring/`.

Grafana is managed separately through the native `grafana-server` systemd service.

## Validation and Testing

The infrastructure has been tested through:

- Service availability checks
- Network connectivity tests
- Department access-control tests
- Windows-to-Samba file access tests
- Docker container deployment tests
- Prometheus monitoring queries
- Backup execution and verification
- File-level restore testing
- Server reboot and service recovery testing
- Bash syntax validation
- Docker Compose configuration validation
- systemd unit validation

The automated health check completed successfully with:

- **19 PASS**
- **0 WARN**
- **0 FAIL**

These results represent the environment's state at the time of testing.

The complete Grafana dashboard visual review remains part of the final project verification.

## Scope and Limitations

This repository contains selected configuration files, automation scripts, deployment definitions, and documentation from the project.

It does not contain:

- Private SSH keys
- Passwords or credentials
- Actual backup archives
- Runtime monitoring data
- Grafana's internal database
- Environment-specific private configuration files

This project is a laboratory implementation intended to demonstrate practical infrastructure administration skills. It is not presented as a fully redundant production environment.

## Documentation

Technical documentation is available in English and German under `docs/`.

It covers architecture, security, backup and recovery, testing, operations and maintenance, troubleshooting, and configuration references.

## Author

**Nordlicht GmbH – Enterprise Linux Server Infrastructure**

A practical portfolio project focused on Linux system administration, infrastructure security, automation, and monitoring.
