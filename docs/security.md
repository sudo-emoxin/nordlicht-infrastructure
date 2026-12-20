# Nordlicht GmbH – Security Policies

## 1. Purpose

This document describes the security controls implemented in the Nordlicht GmbH Linux infrastructure.

The objective is to reduce unauthorized access, protect company data, restrict network exposure, and improve the reliability of system operations.

## 2. Access Control

### User and Group Management

Access is organized according to company departments.

| Account | Group | Access |
|---|---|---|
| emoxin | sudo, it-admins | System administration |
| hr-user | hr, nordlicht-shared | HR and shared resources |
| finance-user | finance, nordlicht-shared | Finance and shared resources |
| employee-user | employees, nordlicht-shared | General and shared resources |

Department test accounts do not have sudo privileges.

### File Permissions

Department directories use restrictive permissions and SetGID.

| Directory | Owner | Group | Permissions |
|---|---|---|---|
| /srv/nordlicht/departments/hr | root | hr | 2770 |
| /srv/nordlicht/departments/finance | root | finance | 2770 |
| /srv/nordlicht/departments/general | root | employees | 2770 |
| /srv/nordlicht/shared | root | nordlicht-shared | 2770 |
| /srv/nordlicht/backups | root | root | 700 |

The shared directory uses default ACLs to support collaborative access.

The backup directory is restricted to root.

## 3. SSH Security

OpenSSH is configured with the following security controls:

- Root login disabled
- Public-key authentication enabled
- Password authentication disabled
- Keyboard-interactive authentication disabled
- Maximum authentication attempts limited to three
- X11 forwarding disabled
- SSH access restricted to the authorized `emoxin` account

The SSH configuration is validated before reloading the service.

## 4. Firewall Policy

UFW is enabled with the following default policies:

- Incoming traffic: deny
- Outgoing traffic: allow
- Routed traffic: deny

Permitted services:

| Service | Port | Access |
|---|---|---|
| SSH | TCP 22 | Administration |
| HTTP | TCP 80 | Web portal |
| Samba | TCP 137-138 UDP, 139 and 445 TCP | Permitted subnet only |

Docker-published application traffic is additionally restricted through the `DOCKER-USER` chain.

The Podinfo application is bound to the server's configured IPv4 address and its intended network access is restricted.

Prometheus and Grafana are bound to localhost. Grafana is accessed through SSH port forwarding.

## 5. Intrusion Prevention

Fail2ban protects the SSH service.

Configured SSH jail:

| Setting | Value |
|---|---|
| Maximum retries | 3 |
| Find time | 10 minutes |
| Ban time | 1 hour |

The configuration is validated and the Fail2ban service is enabled.

## 6. Automatic Security Updates

Unattended Upgrades is enabled.

The configuration allows automatic updates from the configured Ubuntu security repositories.

Automatic system reboot is not enabled by this project configuration.

## 7. Samba Security

Samba is configured with the following restrictions:

- Guest access disabled
- User authentication required
- Minimum SMB protocol set to SMB2
- Department shares restricted to their respective Linux groups
- Shared resources restricted to members of `nordlicht-shared`

Windows client tests verified both permitted access and denied cross-department access.

## 8. Docker Container Security

Container security controls include:

- Read-only root filesystem where applicable
- All Linux capabilities dropped
- `no-new-privileges` enabled
- Explicit port binding
- Restricted application network access

Monitoring services are not exposed directly to the external network.

## 9. Backup Security

Backup directories are owned by root and use restrictive permissions.

The backup process includes SSH configuration files, which may contain sensitive host keys.

Therefore:

- Backup archives must not be committed to Git.
- Backup storage must remain access-controlled.
- Private keys and credentials must never be published.
- Recovery procedures should preserve original file permissions and ownership.

## 10. Security Validation

The following controls have been tested:

- SSH key-based login
- Rejection of unauthorized SSH authentication methods
- UFW activation and connectivity after enabling the firewall
- Department-specific file access
- Samba authentication and access restrictions
- Docker application connectivity
- Monitoring interface exposure
- Service recovery after server reboot

## 11. Scope and Limitations

This project demonstrates practical security controls in a single-server laboratory environment.

It does not include a dedicated SIEM platform, centralized identity management, enterprise certificate infrastructure, or external security monitoring.

Security settings should be reviewed and adapted before any production deployment.
