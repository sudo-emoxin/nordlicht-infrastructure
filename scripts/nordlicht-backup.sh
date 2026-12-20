#!/usr/bin/env bash

set -Eeuo pipefail

# ==================================================
# Nordlicht GmbH
# Enterprise Linux Backup System
# ==================================================

BACKUP_ROOT="/srv/nordlicht/backups"
DAILY_DIR="${BACKUP_ROOT}/daily"
WEEKLY_DIR="${BACKUP_ROOT}/weekly"
LOG_DIR="${BACKUP_ROOT}/logs"

DAILY_RETENTION=7
WEEKLY_RETENTION=4

TIMESTAMP="$(date '+%Y-%m-%d_%H-%M-%S')"
HOST="$(hostname)"

MODE="${1:-daily}"

case "$MODE" in
    daily)
        BACKUP_DIR="$DAILY_DIR"
        ;;
    weekly)
        BACKUP_DIR="$WEEKLY_DIR"
        ;;
    *)
        echo "Usage: $0 [daily|weekly]"
        exit 1
        ;;
esac

DESTINATION="${BACKUP_DIR}/${TIMESTAMP}_$$"
LOG_FILE="${LOG_DIR}/backup-${MODE}-${TIMESTAMP}_$$.log"
LOCK_FILE="/run/lock/nordlicht-backup.lock"

SOURCES=(
    "/srv/nordlicht/"
    "/etc/samba/"
    "/etc/nginx/"
    "/var/www/nordlicht/"
    "/etc/ssh/"
    "/etc/ufw/"
    "/etc/fail2ban/"
)

# --------------------------------------------------
# Root privilege check
# --------------------------------------------------

if [[ "$EUID" -ne 0 ]]; then
    echo "ERROR: This script must run as root."
    exit 1
fi

# --------------------------------------------------
# Required commands
# --------------------------------------------------

for command in rsync flock date tee du hostname install find sort; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "ERROR: Required command not found: $command"
        exit 1
    fi
done

# --------------------------------------------------
# Validate source directories
# --------------------------------------------------

for SOURCE in "${SOURCES[@]}"; do
    if [[ ! -d "$SOURCE" ]]; then
        echo "ERROR: Source directory does not exist: $SOURCE"
        exit 1
    fi
done

# --------------------------------------------------
# Prepare directories
# --------------------------------------------------

install -d -o root -g root -m 700 \
    "$BACKUP_ROOT" \
    "$DAILY_DIR" \
    "$WEEKLY_DIR" \
    "$LOG_DIR"

# --------------------------------------------------
# Prevent concurrent execution
# --------------------------------------------------

exec 9>"$LOCK_FILE"

if ! flock -n 9; then
    echo "ERROR: Another backup process is already running."
    exit 1
fi

# --------------------------------------------------
# Create destination
# --------------------------------------------------

mkdir -m 700 "$DESTINATION"

# --------------------------------------------------
# Logging
# --------------------------------------------------

exec > >(tee -a "$LOG_FILE") 2>&1

echo "=================================================="
echo "Nordlicht GmbH - Backup Process"
echo "=================================================="
echo "Mode: $MODE"
echo "Started: $(date)"
echo "Hostname: $HOST"
echo "Destination: $DESTINATION"
echo

# --------------------------------------------------
# Error handler
# --------------------------------------------------

backup_failed() {
    local EXIT_CODE=$?

    trap - ERR

    echo
    echo "ERROR: Backup process failed."
    echo "Exit code: $EXIT_CODE"
    echo "Time: $(date)"

    echo "Removing incomplete backup..."
    rm -rf -- "$DESTINATION"

    echo "Backup failed."
    exit "$EXIT_CODE"
}

trap backup_failed ERR

# --------------------------------------------------
# Execute backup
# --------------------------------------------------

for SOURCE in "${SOURCES[@]}"; do

    NAME="${SOURCE#/}"
    NAME="${NAME%/}"
    NAME="${NAME//\//_}"

    TARGET="${DESTINATION}/${NAME}"

    echo "--------------------------------------------------"
    echo "Source: $SOURCE"
    echo "Target: $TARGET"

    mkdir -m 700 "$TARGET"

    if [[ "$SOURCE" == "/srv/nordlicht/" ]]; then

        rsync -aHAX --numeric-ids \
            --exclude='/backups/' \
            "$SOURCE" "$TARGET/"

    else

        rsync -aHAX --numeric-ids \
            "$SOURCE" "$TARGET/"

    fi

    echo "SUCCESS: $SOURCE"

done

# --------------------------------------------------
# Verify backup contents
# --------------------------------------------------

echo
echo "Verifying backup directories..."

for SOURCE in "${SOURCES[@]}"; do

    NAME="${SOURCE#/}"
    NAME="${NAME%/}"
    NAME="${NAME//\//_}"

    TARGET="${DESTINATION}/${NAME}"

    if [[ ! -d "$TARGET" ]]; then
        echo "ERROR: Missing backup directory: $TARGET"
        false
    fi

done

echo "Backup directory verification successful."

# --------------------------------------------------
# Mark successful backup
# --------------------------------------------------

touch "${DESTINATION}/.backup-complete"

# --------------------------------------------------
# Backup summary
# --------------------------------------------------

echo
echo "=================================================="
echo "Backup Summary"
echo "=================================================="

du -sh "$DESTINATION"

echo
echo "Backup completed successfully."
echo "Finished: $(date)"
echo "Destination: $DESTINATION"

trap - ERR

# --------------------------------------------------
# Retention policy
# --------------------------------------------------

echo
echo "=================================================="
echo "Retention Policy"
echo "=================================================="

if [[ "$MODE" == "daily" ]]; then
    RETENTION="$DAILY_RETENTION"
else
    RETENTION="$WEEKLY_RETENTION"
fi

mapfile -t BACKUPS < <(
    find "$BACKUP_DIR" \
        -mindepth 1 \
        -maxdepth 1 \
        -type d \
        -name '20*' \
        -exec test -f '{}/.backup-complete' \; \
        -print |
    sort -r
)

echo "Backup type: $MODE"
echo "Retention limit: $RETENTION"
echo "Complete backups found: ${#BACKUPS[@]}"

if (( ${#BACKUPS[@]} > RETENTION )); then

    for ((i=RETENTION; i<${#BACKUPS[@]}; i++)); do

        echo "Removing old backup: ${BACKUPS[$i]}"

        rm -rf -- "${BACKUPS[$i]}"

    done

else

    echo "No old backups need removal."

fi

echo
echo "Retention policy completed."
echo "=================================================="

exit 0
