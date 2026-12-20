# Nordlicht GmbH – Testing and Validation Report

## 1. Purpose

This report documents the tests performed to validate the Nordlicht GmbH Enterprise Linux Server Infrastructure.

The objective is to demonstrate that the implemented services, security controls, automation, and monitoring components operate as expected.

## 2. System Validation

| Test | Expected Result | Observed Result | Status |
|---|---|---|---|
| Hostname verification | Correct server hostname | `nord-srv01` | PASS |
| Operating system | Ubuntu Server | Ubuntu Server 26.04.1 LTS | PASS |
| Network connectivity | Internet and DNS available | Connectivity and DNS resolution successful | PASS |
| Failed systemd units | No failed units | No failed units reported during baseline inspection | PASS |
| SSH connectivity | Key-based remote access | Successful | PASS |
| Server reboot | Services recover after reboot | SSH reconnection successful | PASS |

## 3. User and Permission Tests

| Test | Expected Result | Observed Result | Status |
|---|---|---|---|
| HR directory access | HR user can write | Successful | PASS |
| HR access to Finance | Access denied | Permission denied | PASS |
| Finance directory access | Finance user can write | Successful | PASS |
| Finance access to HR | Access denied | Permission denied | PASS |
| Employee general directory | Employee can write | Successful | PASS |
| Employee access to HR and Finance | Access denied | Permission denied | PASS |
| Shared directory | Department users can collaborate | Successful | PASS |
| Backup directory | Department users cannot access | Access denied | PASS |
| Sudo restrictions | Department test users cannot use sudo | Confirmed | PASS |

## 4. SSH and Firewall Tests

| Test | Expected Result | Observed Result | Status |
|---|---|---|---|
| SSH public-key authentication | Login succeeds | Successful | PASS |
| Root SSH login | Disabled | Verified in effective configuration | PASS |
| Password-based SSH authentication | Disabled | Verified in effective configuration | PASS |
| SSH user restriction | Only authorized account permitted | Verified | PASS |
| UFW activation | Firewall active | Confirmed | PASS |
| SSH after UFW activation | Remote administration remains available | Successful | PASS |
| Fail2ban SSH jail | Enabled and running | Confirmed | PASS |

## 5. Web and File Service Tests

| Test | Expected Result | Observed Result | Status |
|---|---|---|---|
| Nginx service | Active | Active | PASS |
| Company portal | Accessible from laptop | Successful | PASS |
| Samba service | Active | Active | PASS |
| Windows SMB connectivity | TCP 445 reachable | Successful | PASS |
| HR share access | Authorized user can connect | Successful | PASS |
| Finance share restriction | Unauthorized HR user denied | Access denied | PASS |
| General share access | Employee can connect | Successful | PASS |
| Shared share access | Authorized department users can connect | Successful | PASS |

## 6. Backup Tests

| Test | Expected Result | Observed Result | Status |
|---|---|---|---|
| Daily backup | Completes successfully | Successful | PASS |
| Weekly backup | Completes successfully | Successful | PASS |
| Backup completion marker | Created after successful run | Confirmed | PASS |
| Backup logging | Log file created | Confirmed | PASS |
| Daily timer | Enabled and active | Confirmed | PASS |
| Weekly timer | Enabled and active | Confirmed | PASS |
| File-level restore | Selected data can be restored | Verified | PASS |

The tests confirmed backup execution and a file-level restoration. A complete disaster recovery exercise has not been performed.

## 7. Docker Tests

| Test | Expected Result | Observed Result | Status |
|---|---|---|---|
| Docker Engine | Active | Active | PASS |
| Docker Compose | Configuration valid | Confirmed | PASS |
| Podinfo container | Running | Running | PASS |
| Node Exporter container | Running | Running | PASS |
| Prometheus container | Running | Running | PASS |
| Podinfo HTTP endpoint | Returns HTTP 200 | Confirmed | PASS |
| Container read-only filesystem | Enabled where configured | Verified | PASS |
| Linux capabilities | Dropped | Verified | PASS |
| No-new-privileges | Enabled | Verified | PASS |
| Docker firewall rule | Persistent after reboot | Confirmed | PASS |

Docker Hub image retrieval was unavailable in the test environment. Required images were obtained from alternative registries.

## 8. Monitoring Tests

| Test | Expected Result | Observed Result | Status |
|---|---|---|---|
| Prometheus service | Healthy | Healthy | PASS |
| Node Exporter target | UP | UP | PASS |
| Prometheus self-monitoring target | UP | UP | PASS |
| Prometheus API | Responds successfully | Confirmed | PASS |
| Grafana service | Active | Active | PASS |
| Grafana data source | Prometheus query succeeds | Confirmed | PASS |

Final visual verification of all dashboard panels is reserved for the final project review.

## 9. Automated Health Check

The automated health-check script was executed after the server reboot.

Observed result:

| Category | Result |
|---|---:|
| PASS | 19 |
| WARN | 0 |
| FAIL | 0 |
| Overall Status | HEALTHY |

The health check verified system services, Docker containers, resource utilization, backup availability, UFW status, and Prometheus health.

## 10. Overall Assessment

The implemented infrastructure passed the documented functional and operational tests.

The test results demonstrate:

- Successful Linux service deployment
- Department-based access control
- SSH and firewall hardening
- Windows interoperability through Samba
- Automated backup execution
- File-level recovery capability
- Container deployment and security configuration
- Prometheus monitoring functionality
- Service recovery after reboot

The project remains a single-server laboratory implementation. High availability, off-site backup replication, and full disaster recovery are outside the current scope.
