#!/usr/bin/env bash

set -Eeuo pipefail

# ==================================================
# Nordlicht GmbH
# Enterprise Infrastructure Health Check
# ==================================================

HOSTNAME="$(hostname)"
TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S')"

PASS=0
WARN=0
FAIL=0

check_pass() {
    echo "[PASS] $1"
    ((PASS+=1))
}

check_warn() {
    echo "[WARN] $1"
    ((WARN+=1))
}

check_fail() {
    echo "[FAIL] $1"
    ((FAIL+=1))
}

echo "=================================================="
echo "Nordlicht GmbH - Infrastructure Health Check"
echo "=================================================="
echo "Hostname: $HOSTNAME"
echo "Date: $TIMESTAMP"
echo

# Service checks
echo "---- System Services ----"

SERVICES=(
    ssh
    nginx
    smbd
    docker
    fail2ban
    unattended-upgrades
    grafana-server
    nordlicht-backup-daily.timer
    nordlicht-backup-weekly.timer
    nordlicht-docker-firewall
)

for SERVICE in "${SERVICES[@]}"; do
    if systemctl is-active --quiet "$SERVICE"; then
        check_pass "$SERVICE is active"
    else
        check_fail "$SERVICE is not active"
    fi
done

# Docker container checks
echo
echo "---- Docker Containers ----"

if command -v docker >/dev/null 2>&1; then
    CONTAINERS=(
        nordlicht-podinfo
        nordlicht-node-exporter
        nordlicht-prometheus
    )

    for CONTAINER in "${CONTAINERS[@]}"; do
        if docker inspect "$CONTAINER" >/dev/null 2>&1; then
            STATE="$(docker inspect -f '{{.State.Status}}' "$CONTAINER")"

            if [[ "$STATE" == "running" ]]; then
                check_pass "$CONTAINER is running"
            else
                check_fail "$CONTAINER state: $STATE"
            fi
        else
            check_fail "$CONTAINER does not exist"
        fi
    done
else
    check_fail "Docker command not found"
fi

# Disk usage
echo
echo "---- Disk Usage ----"

DISK_USAGE="$(df -P / | awk 'NR==2 {gsub(/%/,"",$5); print $5}')"

if [[ "$DISK_USAGE" =~ ^[0-9]+$ ]]; then
    if (( DISK_USAGE < 80 )); then
        check_pass "Root filesystem usage: ${DISK_USAGE}%"
    elif (( DISK_USAGE < 90 )); then
        check_warn "Root filesystem usage: ${DISK_USAGE}%"
    else
        check_fail "Root filesystem usage: ${DISK_USAGE}%"
    fi
else
    check_fail "Unable to determine disk usage"
fi

# Memory usage
echo
echo "---- Memory Usage ----"

MEMORY_AVAILABLE="$(awk '/MemAvailable/ {print $2}' /proc/meminfo)"
MEMORY_TOTAL="$(awk '/MemTotal/ {print $2}' /proc/meminfo)"

if [[ "$MEMORY_AVAILABLE" =~ ^[0-9]+$ && "$MEMORY_TOTAL" =~ ^[0-9]+$ ]] && (( MEMORY_TOTAL > 0 )); then
    MEMORY_USED=$((100 - MEMORY_AVAILABLE * 100 / MEMORY_TOTAL))

    if (( MEMORY_USED < 80 )); then
        check_pass "Memory usage: ${MEMORY_USED}%"
    elif (( MEMORY_USED < 90 )); then
        check_warn "Memory usage: ${MEMORY_USED}%"
    else
        check_fail "Memory usage: ${MEMORY_USED}%"
    fi
else
    check_fail "Unable to determine memory usage"
fi

# Backup checks
echo
echo "---- Backup Status ----"

for TYPE in daily weekly; do
    BACKUP_DIR="/srv/nordlicht/backups/$TYPE"

    if [[ -d "$BACKUP_DIR" ]]; then
        LATEST_BACKUP="$(
            find "$BACKUP_DIR" \
                -mindepth 1 \
                -maxdepth 1 \
                -type d \
                -name '20*' \
                -exec test -f '{}/.backup-complete' \; \
                -printf '%f\n' |
            sort -r |
            head -n 1
        )"

        if [[ -n "$LATEST_BACKUP" ]]; then
            check_pass "$TYPE backup exists: $LATEST_BACKUP"
        else
            check_warn "No completed $TYPE backup found"
        fi
    else
        check_fail "$TYPE backup directory missing"
    fi
done

# Firewall
echo
echo "---- Firewall ----"

if ufw status | grep -q '^Status: active'; then
    check_pass "UFW firewall is active"
else
    check_fail "UFW firewall is inactive"
fi

# Prometheus API
echo
echo "---- Monitoring ----"

if curl -fsS http://127.0.0.1:9090/-/healthy >/dev/null 2>&1; then
    check_pass "Prometheus health endpoint is responding"
else
    check_fail "Prometheus health endpoint is unavailable"
fi

# Summary
echo
echo "=================================================="
echo "Health Check Summary"
echo "=================================================="
echo "PASS: $PASS"
echo "WARN: $WARN"
echo "FAIL: $FAIL"
echo

if (( FAIL > 0 )); then
    echo "Overall Status: CRITICAL"
    exit 2
elif (( WARN > 0 )); then
    echo "Overall Status: WARNING"
    exit 1
else
    echo "Overall Status: HEALTHY"
    exit 0
fi
