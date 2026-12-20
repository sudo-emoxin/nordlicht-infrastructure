# Nordlicht GmbH – Configuration Reference

## 1. Purpose

This document provides a central reference for the main configuration files, automation scripts, systemd units, and service locations used in the Nordlicht GmbH Enterprise Linux Server Infrastructure.

It is intended to support system administration, troubleshooting, maintenance, and future development.

## 2. System Information

| Component | Configuration |
|---|---|
| Hostname | `nord-srv01` |
| Operating System | Ubuntu Server 26.04.1 LTS |
| Architecture | x86-64 |
| Network Interface | `ens33` |
| Network Mode | VMware NAT with DHCP reservation |
| Server IPv4 Address | `192.0.2.10` |
| Main Project Directory | `/opt/nordlicht/` |
| Git Repository | `/home/emoxin/nordlicht-infrastructure/` |

The server address is specific to the laboratory environment. It must be adapted when deploying the project in another network.

## 3. Project Directory Structure

The operational project files are organized as follows:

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

The Git repository contains portable deployment examples, scripts, documentation, and systemd unit files.

Runtime data and monitoring databases are excluded from version control.

## 4. Network and Firewall Configuration

| Component | Configuration Location | Purpose |
|---|---|---|
| Netplan | `/etc/netplan/00-installer-config.yaml` | Network interface configuration |
| UFW | `/etc/ufw/` | Host firewall |
| Docker firewall service | `/etc/systemd/system/nordlicht-docker-firewall.service` | Docker published-port restrictions |
| Docker firewall environment | `/etc/default/nordlicht-docker-firewall` | Interface and permitted subnet |
| Windows hosts file | `C:\Windows\System32\drivers\etc\hosts` | Internal portal name resolution |

The VMware DHCP reservation is configured on the laptop in the VMware DHCP configuration file.

The Podinfo Compose deployment uses an environment variable for the server IPv4 address. The actual deployment environment must provide `NORDLICHT_SERVER_IP`.

## 5. SSH Configuration

| File | Purpose |
|---|---|
| `/etc/ssh/sshd_config` | Main SSH daemon configuration |
| `/etc/ssh/sshd_config.d/50-cloud-init.conf` | Cloud-init SSH settings |
| `/etc/ssh/sshd_config.d/99-nordlicht-hardening.conf` | Nordlicht SSH security settings |
| `/home/emoxin/.ssh/authorized_keys` | Authorized public keys |

Important effective settings:

| Setting | Value |
|---|---|
| PermitRootLogin | no |
| PubkeyAuthentication | yes |
| PasswordAuthentication | no |
| KbdInteractiveAuthentication | no |
| MaxAuthTries | 3 |
| X11Forwarding | no |
| AllowUsers | emoxin |

Validate SSH configuration before applying changes:

```bash
sudo sshd -t
sudo sshd -T
```

## 6. Web Server Configuration

| Component | Location |
|---|---|
| Nginx site configuration | `/etc/nginx/sites-available/nordlicht` |
| Enabled site | `/etc/nginx/sites-enabled/nordlicht` |
| Web root | `/var/www/nordlicht/` |
| Access log | `/var/log/nginx/nordlicht_access.log` |
| Error log | `/var/log/nginx/nordlicht_error.log` |

Validate the Nginx configuration:

```bash
sudo nginx -t
```

The internal portal is served over HTTP on TCP port 80.

## 7. Samba Configuration

| Component | Location |
|---|---|
| Main configuration | `/etc/samba/smb.conf` |
| Original configuration backup | `/etc/samba/smb.conf.original` |
| HR share | `/srv/nordlicht/departments/hr/` |
| Finance share | `/srv/nordlicht/departments/finance/` |
| General share | `/srv/nordlicht/departments/general/` |
| Shared directory | `/srv/nordlicht/shared/` |

Samba validation:

```bash
sudo testparm -s
```

Department access is controlled through Linux groups and Samba share restrictions.

## 8. Backup Configuration

| Component | Location |
|---|---|
| Backup script | `/usr/local/sbin/nordlicht/nordlicht-backup.sh` |
| Backup root | `/srv/nordlicht/backups/` |
| Daily backups | `/srv/nordlicht/backups/daily/` |
| Weekly backups | `/srv/nordlicht/backups/weekly/` |
| Backup logs | `/srv/nordlicht/backups/logs/` |

Systemd units:

- `/etc/systemd/system/nordlicht-backup-daily.service`
- `/etc/systemd/system/nordlicht-backup-daily.timer`
- `/etc/systemd/system/nordlicht-backup-weekly.service`
- `/etc/systemd/system/nordlicht-backup-weekly.timer`

## 9. Security Configuration

| Component | Configuration Location |
|---|---|
| UFW | `/etc/ufw/` |
| Fail2ban SSH jail | `/etc/fail2ban/jail.d/nordlicht-sshd.local` |
| Automatic update schedule | `/etc/apt/apt.conf.d/20auto-upgrades` |
| Automatic update policy | `/etc/apt/apt.conf.d/50unattended-upgrades` |
| SSH hardening | `/etc/ssh/sshd_config.d/99-nordlicht-hardening.conf` |

Fail2ban configuration validation:

```bash
sudo fail2ban-client -t
```

## 10. Docker Configuration

### Podinfo

| Component | Location |
|---|---|
| Compose file | `/opt/nordlicht/podinfo/compose.yaml` |
| Container name | `nordlicht-podinfo` |
| Internal container port | `9898` |
| Published host port | `8080` |

The published port is bound to the configured server IPv4 address.

### Monitoring Stack

| Component | Location |
|---|---|
| Compose file | `/opt/nordlicht/monitoring/compose.yaml` |
| Prometheus configuration | `/opt/nordlicht/monitoring/prometheus/prometheus.yml` |
| Prometheus data | `/opt/nordlicht/monitoring/data/prometheus/` |
| Grafana data | `/opt/nordlicht/monitoring/data/grafana/` |
| Prometheus host port | `127.0.0.1:9090` |
| Grafana host port | `127.0.0.1:3000` |
| Node Exporter container port | `9100` |

Prometheus and Grafana are restricted to localhost access.

## 11. Automation Scripts

| Script | Location | Purpose |
|---|---|---|
| Backup | `/usr/local/sbin/nordlicht/nordlicht-backup.sh` | Daily and weekly backups |
| Health Check | `/usr/local/sbin/nordlicht/nordlicht-health-check.sh` | Infrastructure health validation |

Health-check systemd units:

- `/etc/systemd/system/nordlicht-health-check.service`
- `/etc/systemd/system/nordlicht-health-check.timer`

## 12. Service Management Reference

| Service | systemd Unit | Purpose |
|---|---|---|
| SSH | `ssh.service` | Remote administration |
| Nginx | `nginx.service` | Internal web portal |
| Samba | `smbd.service` | File sharing |
| Docker | `docker.service` | Container runtime |
| Fail2ban | `fail2ban.service` | SSH intrusion prevention |
| Grafana | `grafana-server.service` | Monitoring dashboards |
| Daily Backup | `nordlicht-backup-daily.timer` | Scheduled daily backup |
| Weekly Backup | `nordlicht-backup-weekly.timer` | Scheduled weekly backup |
| Health Check | `nordlicht-health-check.timer` | Scheduled health validation |
| Docker Firewall | `nordlicht-docker-firewall.service` | Persistent Docker firewall rule |

## 13. Sensitive Configuration and Version Control

The following data must not be committed to the Git repository:

- SSH private host keys
- User credentials and passwords
- Samba password database
- Backup contents
- Monitoring runtime data
- Environment files containing actual deployment values
- Private certificates and keys

The repository provides example configuration files for environment-specific settings.

## 14. Conclusion

This reference provides a centralized overview of the infrastructure's configuration files, service locations, scripts, and operational components.

It supports consistent administration and makes the project easier to review, maintain, and extend.
