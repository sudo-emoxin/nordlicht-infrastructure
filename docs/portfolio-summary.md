# Portfolio Summary – Nordlicht GmbH Enterprise Linux Infrastructure

## Project overview

Designed, implemented, secured, and documented a small-business Linux server environment using Ubuntu Server 26.04 LTS. The project demonstrates practical system administration, network services, access control, container operations, monitoring, backup automation, and operational documentation.

## Environment and technologies

- Ubuntu Server 26.04 LTS on VMware Workstation
- OpenSSH with Ed25519 public-key authentication and hardened server settings
- UFW, Fail2ban, and unattended security upgrades
- Nginx internal company portal
- Samba departmental file shares with group-based access control and ACLs
- Docker Engine and Docker Compose
- Prometheus and Node Exporter for metrics collection
- Grafana OSS for monitoring dashboards, accessed through an SSH tunnel
- Rsync backup scripts with daily and weekly systemd timers
- Bash health-check automation and systemd scheduling
- Git and GitHub; English and German technical documentation

## Work completed

- Created Linux users and departmental groups, then applied least-privilege permissions to HR, Finance, General, Shared, and backup directories.
- Configured SSH key-based administration, disabled password-based SSH login, and prohibited direct root login.
- Applied host firewall rules, SSH brute-force protection, and automatic security updates.
- Deployed an internal Nginx portal and Samba shares; verified Windows client access and departmental restrictions.
- Deployed containerized services with restrictive container settings and limited published-port exposure.
- Configured Prometheus scraping and Grafana monitoring; verified Prometheus targets and datasource connectivity.
- Automated daily and weekly backups with retention handling and completion markers; performed file-level restore verification.
- Built a health-check script that reports service, container, disk, memory, backup, firewall, and Prometheus status through the systemd journal.

## Verification

- Confirmed SSH key authentication from the Windows laptop.
- Verified Nginx access through the internal company hostname.
- Tested Samba authentication, file creation, and cross-department access denial from Windows.
- Confirmed Docker containers were running and Podinfo returned HTTP 200.
- Verified Prometheus targets were healthy and Grafana successfully queried Prometheus.
- Executed backup jobs and verified backup completion markers and a file-level restore.
- Executed the automated health check successfully with 19 PASS, 0 WARN, and 0 FAIL at the recorded test run.

## Project repository

https://github.com/sudo-emoxin/nordlicht-infrastructure

## Scope and lab context

This is a self-directed portfolio lab, not a production deployment. It runs on a single Ubuntu Server hosted by VMware Workstation and uses a private NAT network. The architecture and documentation describe the implemented lab configuration; they should not be interpreted as evidence of a multi-server production environment.
