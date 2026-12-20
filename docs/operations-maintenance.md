# Nordlicht GmbH – Operations and Maintenance

## 1. Purpose

This document describes routine administration and maintenance procedures for the Nordlicht GmbH Linux infrastructure.

It provides operational commands for checking service health, monitoring system resources, reviewing logs, managing backups, and performing basic troubleshooting.

## 2. Service Management

The following commands are used to inspect and manage system services.

Check the status of an individual service:

```bash
sudo systemctl status nginx
```

Check multiple services:

```bash
sudo systemctl is-active ssh nginx smbd docker fail2ban grafana-server
```

Restart a service when required:

```bash
sudo systemctl restart nginx
```

Reload a service after a validated configuration change:

```bash
sudo systemctl reload nginx
```

Before restarting or reloading a service, validate its configuration whenever the service supports a validation command.

## 3. System Resource Monitoring

### Disk Usage

Check filesystem capacity:

```bash
df -h
```

Inspect directory-level disk usage:

```bash
sudo du -xhd1 /
```

The root filesystem should be monitored regularly. Investigate unexpected growth before available space becomes critically low.

### Memory Usage

Check RAM and swap utilization:

```bash
free -h
```

Inspect processes consuming the most memory:

```bash
ps aux --sort=-%mem | head
```

### CPU Usage

Inspect running processes:

```bash
top
```

Check the number of available processing units:

```bash
nproc
```

## 4. Network Monitoring

Display network interfaces and IP addresses:

```bash
ip -br addr
```

Display the routing table:

```bash
ip route
```

Check network connectivity:

```bash
ping -c 4 1.1.1.1
```

Check DNS resolution:

```bash
getent hosts archive.ubuntu.com
```

Inspect listening TCP and UDP sockets:

```bash
sudo ss -tulpn
```

## 5. Log Management

Review recent system messages:

```bash
sudo journalctl -p warning -n 50
```

Review logs for a specific service:

```bash
sudo journalctl -u nginx -n 50
```

Follow service logs in real time:

```bash
sudo journalctl -u docker -f
```

Review Nginx access and error logs:

```bash
sudo tail -n 50 /var/log/nginx/nordlicht_access.log
sudo tail -n 50 /var/log/nginx/nordlicht_error.log
```

Review Fail2ban status:

```bash
sudo fail2ban-client status
sudo fail2ban-client status sshd
```

## 6. Backup Operations

Run a daily backup manually:

```bash
sudo /usr/local/sbin/nordlicht/nordlicht-backup.sh daily
```

Run a weekly backup manually:

```bash
sudo /usr/local/sbin/nordlicht/nordlicht-backup.sh weekly
```

Inspect scheduled backup timers:

```bash
systemctl list-timers --all | grep nordlicht
```

Inspect backup directories:

```bash
sudo ls -lah /srv/nordlicht/backups/daily
sudo ls -lah /srv/nordlicht/backups/weekly
```

Inspect backup logs:

```bash
sudo ls -lah /srv/nordlicht/backups/logs
```

A backup should be considered complete only when its `.backup-complete` marker exists.

## 7. Monitoring Operations

Check Prometheus health:

```bash
curl -fsS http://127.0.0.1:9090/-/healthy
```

Check the Docker containers:

```bash
sudo docker compose -f /opt/nordlicht/monitoring/compose.yaml ps
```

Inspect container logs:

```bash
sudo docker logs --tail 50 nordlicht-prometheus
sudo docker logs --tail 50 nordlicht-node-exporter
sudo docker logs --tail 50 nordlicht-podinfo
```

Grafana is bound to localhost and is accessed from the laptop through SSH port forwarding.

## 8. Docker Operations

List running containers:

```bash
sudo docker ps
```

Inspect Docker resource usage:

```bash
sudo docker stats --no-stream
```

Inspect Docker disk consumption:

```bash
sudo docker system df
```

Validate a Compose configuration:

```bash
sudo docker compose -f /opt/nordlicht/podinfo/compose.yaml config
```

Apply a validated Compose configuration:

```bash
sudo docker compose -f /opt/nordlicht/podinfo/compose.yaml up -d
```

Avoid removing images, volumes, or containers without checking their purpose and dependencies.

## 9. Security Maintenance

Check firewall status:

```bash
sudo ufw status verbose
```

Review Fail2ban:

```bash
sudo fail2ban-client status sshd
```

Check pending package updates:

```bash
sudo apt update
apt list --upgradable
```

Review automatic security update service:

```bash
systemctl status unattended-upgrades
```

Review SSH configuration before applying changes:

```bash
sudo sshd -t
sudo sshd -T
```

Keep an existing SSH session open when changing remote access settings. Verify a new connection before closing the original session.

## 10. Automated Health Check

Run the infrastructure health-check script:

```bash
sudo /usr/local/sbin/nordlicht/nordlicht-health-check.sh
```

Review the most recent systemd execution:

```bash
sudo journalctl -u nordlicht-health-check.service -n 100
```

The health check reports PASS, WARN, and FAIL results for the configured infrastructure components.

## 11. Maintenance Recommendations

Recommended routine activities:

| Frequency | Activity |
|---|---|
| Daily | Review health-check results and backup status |
| Weekly | Review disk usage, service logs, and security updates |
| Monthly | Review user accounts, access permissions, and firewall rules |
| Periodically | Perform file-level recovery tests |
| After configuration changes | Validate configuration and verify service operation |
| After system updates | Check service health and confirm remote access |

## 12. Operational Precautions

- Keep SSH access available during remote administration.
- Validate configuration files before restarting services.
- Protect backup data and private keys.
- Monitor available disk space before deploying additional services.
- Avoid exposing internal monitoring interfaces directly to external networks.
- Document significant configuration changes.
- Test recovery procedures rather than assuming backups are usable.

## 13. Conclusion

These procedures provide a consistent approach to routine administration, monitoring, security maintenance, and backup operations.

Regular execution of these checks helps maintain the reliability and operational stability of the Nordlicht GmbH Linux infrastructure.
