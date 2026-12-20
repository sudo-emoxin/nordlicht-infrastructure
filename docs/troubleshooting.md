# Nordlicht GmbH – Troubleshooting Guide

## 1. Purpose

This document records troubleshooting procedures and relevant issues encountered during the implementation of the Nordlicht GmbH Linux infrastructure.

It focuses on practical diagnosis, root-cause analysis, corrective actions, and verification.

## 2. Docker Hub Registry Access Denied

### Symptoms

Docker image retrieval from Docker Hub failed with:

```text
403 Forbidden
RBAC: access denied
```

The issue affected requests to both `registry-1.docker.io` and `auth.docker.io`.

### Diagnosis

The registry endpoints were tested independently using `curl`.

The server received HTTP 403 responses from Docker Hub, while the GitHub Container Registry endpoint was reachable.

### Resolution

Required container images were obtained from alternative registries:

- Podinfo from GitHub Container Registry (GHCR)
- Prometheus from GitHub Container Registry (GHCR)
- Node Exporter from Quay.io

Docker Engine and Compose were verified independently of Docker Hub access.

### Verification

The images were downloaded successfully, containers started, and the Podinfo HTTP endpoint returned HTTP 200.

## 3. Docker Published Ports and UFW

### Symptoms

The Podinfo application was reachable from the laptop even though no corresponding UFW rule for port 8080 had been created.

### Diagnosis

Docker-managed iptables rules were inspected.

The investigation showed that Docker's port publishing modifies packet forwarding and NAT rules. Published container ports therefore require additional firewall consideration and cannot be assumed to follow ordinary UFW incoming rules.

### Resolution

A restrictive rule was added to the `DOCKER-USER` chain.

The rule limits traffic to the configured VMware NAT subnet and the Podinfo published port.

A systemd service was created to restore the firewall rule after Docker starts.

### Verification

The rule was present after a server reboot, and the authorized laptop could still access Podinfo.

## 4. Docker IPv6 Exposure

### Symptoms

The Docker port inspection showed that the published port was bound to both IPv4 and IPv6 wildcard addresses.

### Diagnosis

The IPv4 firewall rule did not provide an equivalent IPv6 restriction.

The Docker port mapping was inspected with:

```bash
sudo docker port nordlicht-podinfo
```

### Resolution

The Compose port mapping was changed to bind explicitly to the server's IPv4 address instead of all interfaces.

### Verification

Docker reported the explicit IPv4 binding, and the laptop successfully accessed the application over the intended network.

## 5. SSH Access After Firewall Changes

### Risk

Enabling or modifying a firewall can interrupt remote administration if SSH traffic is not permitted.

### Resolution

An OpenSSH firewall rule was added before UFW was enabled.

The firewall was activated and a new SSH connection was tested from the laptop.

### Verification

Key-based SSH access remained available after firewall activation and after a subsequent server reboot.

## 6. Grafana Remote Access

### Requirement

Grafana should be accessible for administration without exposing its web interface directly to the network.

### Resolution

Grafana was configured to listen on `127.0.0.1`.

An SSH local port-forwarding tunnel was established from the laptop:

```powershell
ssh -N -L 3000:127.0.0.1:3000 -i "$env:USERPROFILE\.ssh\nordlicht_ed25519" YOUR_SSH_USER@192.0.2.10
```

Grafana was then accessed through:

```text
http://localhost:3000
```

### Verification

The Grafana login page and Prometheus data source were accessible through the SSH tunnel.

## 7. Server IP Address Stability

### Requirement

The server address needed to remain stable because it was used by SSH, the Windows hosts file, Docker port binding, and monitoring access.

### Diagnosis

The server initially received its address through DHCP from the VMware NAT network.

### Resolution

A DHCP reservation was configured in the VMware DHCP configuration using the server's network adapter MAC address.

The DHCP service was restarted and the server renewed its lease.

### Verification

The server retained its reserved lab address after a full reboot, and SSH connectivity was restored successfully. The address shown in this public example is a documentation placeholder.

## 8. Service and System Verification

When investigating a service problem, use the following commands.

Check service status:

```bash
sudo systemctl status SERVICE_NAME
```

Review service logs:

```bash
sudo journalctl -u SERVICE_NAME -n 100
```

Check failed systemd units:

```bash
systemctl --failed
```

Check listening ports:

```bash
sudo ss -tulpn
```

Check filesystem capacity:

```bash
df -h
```

Check Docker containers:

```bash
sudo docker ps -a
```

Validate a Docker Compose configuration:

```bash
sudo docker compose -f COMPOSE_FILE config
```

Replace placeholder values with the relevant service or file names.

## 9. Troubleshooting Principles

The following practices were used throughout the project:

1. Reproduce the problem before changing configuration.
2. Collect command output and relevant logs.
3. Identify the affected service or network layer.
4. Change only the configuration required to address the cause.
5. Validate configuration syntax before applying changes.
6. Restart or reload services when necessary.
7. Test the original functionality after the correction.
8. Record the problem, cause, solution, and verification result.

## 10. Conclusion

The project involved practical troubleshooting across Docker networking, registry access, firewall behavior, SSH administration, Grafana access, and DHCP configuration.

Each documented issue was investigated through command-line diagnostics and followed by a verification step.

This approach demonstrates structured Linux troubleshooting and operational problem-solving.
