# Nordlicht GmbH – Infrastructure Architecture

## 1. Overview

The Nordlicht GmbH infrastructure is a simulated small-to-medium-sized enterprise environment built around an Ubuntu Server system.

The architecture provides centralized administration, internal web services, department-based file sharing, containerized applications, automated backups, and infrastructure monitoring.

The design focuses on security, maintainability, service separation, and operational reliability.

## 2. Logical Architecture

The infrastructure is organized into the following logical layers:

### Administration Layer

Responsible for secure server administration and maintenance.

Components:
- OpenSSH
- Linux user and group management
- Sudo privilege management
- systemd service management
- Bash administration scripts

### Security Layer

Responsible for controlling access and protecting system services.

Components:
- UFW host firewall
- Fail2ban SSH protection
- SSH public-key authentication
- Automatic security updates
- Linux file permissions and ACLs
- Samba access restrictions
- Docker container security controls

### Application and File Services Layer

Provides internal services for company departments.

Components:
- Nginx internal company portal
- Samba department shares
- Samba shared directory
- Podinfo container application

### Monitoring Layer

Collects and displays operational metrics.

Components:
- Node Exporter
- Prometheus
- Grafana

### Backup and Automation Layer

Automates routine infrastructure maintenance.

Components:
- Rsync backup script
- Daily and weekly systemd timers
- Backup retention policies
- Infrastructure health-check script
- systemd journal logging

## 3. Service Architecture

| Service | Deployment | Responsibility |
|---|---|---|
| OpenSSH | Native system service | Secure remote administration |
| UFW | Host firewall | Network traffic filtering |
| Fail2ban | Native system service | SSH intrusion prevention |
| Nginx | Native system service | Internal web portal |
| Samba | Native system service | Department file sharing |
| Podinfo | Docker container | Containerized application |
| Node Exporter | Docker container | Host metrics collection |
| Prometheus | Docker container | Metrics collection and storage |
| Grafana | Native system service | Monitoring visualization |

## 4. Network and Access Design

The server uses a network interface configured through DHCP.

The server provides different services through dedicated network ports:

| Port | Protocol | Service | Access Design |
|---|---|---|---|
| 22 | TCP | SSH | Authorized administration |
| 80 | TCP | Nginx | Internal web access |
| 137-138 | UDP | Samba NetBIOS | Restricted to permitted subnet |
| 139, 445 | TCP | Samba | Restricted to permitted subnet |
| 8080 | TCP | Podinfo | Restricted to permitted subnet |
| 9090 | TCP | Prometheus | Localhost only |
| 3000 | TCP | Grafana | Localhost only |

Grafana and Prometheus are not directly exposed to the external network.

Grafana administration is accessed through an SSH local port-forwarding tunnel.

## 5. Department Access Model

Linux groups define access to department directories.

| Department | Linux Group | Directory |
|---|---|---|
| Human Resources | hr | /srv/nordlicht/departments/hr |
| Finance | finance | /srv/nordlicht/departments/finance |
| General Employees | employees | /srv/nordlicht/departments/general |
| Shared Resources | nordlicht-shared | /srv/nordlicht/shared |

The department directories use restrictive permissions and SetGID to preserve group ownership for newly created files.

The shared directory uses default ACLs to support collaborative access.

The backup directory is restricted to root.

## 6. Backup Architecture

The backup system protects selected application data and system configuration.

Backup sources include:

- /srv/nordlicht/
- /etc/samba/
- /etc/nginx/
- /var/www/nordlicht/
- /etc/ssh/
- /etc/ufw/
- /etc/fail2ban/

The backup destination is:

`/srv/nordlicht/backups/`

The backup system maintains separate daily and weekly backup directories.

Retention limits:
- 7 daily backups
- 4 weekly backups

Backup execution is scheduled through systemd timers.

The backup directory is excluded from its own backup operation to prevent recursive copying.

## 7. Monitoring Architecture

Node Exporter collects operating system metrics.

Prometheus scrapes metrics from Node Exporter and its own endpoint.

Grafana connects to Prometheus and visualizes the collected data.

The monitoring dashboard is designed to display:

- CPU usage
- Memory usage
- Root filesystem usage
- Network receive traffic
- Network transmit traffic
- System uptime

Prometheus data retention is configured for a maximum of seven days and a storage limit of 512 MB.

## 8. Container Architecture

Docker Engine provides the container runtime.

Docker Compose manages the application and monitoring containers.

The deployed containers include:

- Podinfo
- Node Exporter
- Prometheus

Security controls include read-only container filesystems where applicable, dropped Linux capabilities, and the `no-new-privileges` security option.

Prometheus is published on localhost only. Podinfo is bound to the server's configured IPv4 address.

## 9. Design Considerations

The architecture uses a single-server design intended for a practical laboratory environment.

Important considerations:

- Native services are used where they provide straightforward system integration.
- Docker is used for isolated application and monitoring workloads.
- Administrative interfaces are not exposed directly to the network.
- Access to department data is controlled through Linux permissions and groups.
- Backup and health-check operations are automated.
- Environment-specific network settings are kept outside the public repository.

## 10. Limitations

This implementation is a single-server laboratory environment.

It does not provide:
- High availability
- Automatic failover
- Distributed storage
- Redundant network paths
- Off-site backup replication

These capabilities would be considered in a larger production deployment.
