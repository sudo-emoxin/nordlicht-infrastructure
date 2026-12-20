# Nordlicht GmbH – Backup and Recovery

## 1. Overview

This document describes the backup and recovery strategy implemented for the Nordlicht GmbH Linux infrastructure.

The objective is to protect important company data and system configuration, automate backup operations, maintain historical copies, and provide a documented file-level recovery procedure.

The backup solution is based on Bash, Rsync, and systemd timers.

## 2. Backup Scope

The backup script protects the following directories:

| Source Directory | Purpose |
|---|---|
| `/srv/nordlicht/` | Department shares and company data |
| `/etc/samba/` | Samba configuration |
| `/etc/nginx/` | Nginx configuration |
| `/var/www/nordlicht/` | Internal company portal |
| `/etc/ssh/` | SSH configuration and host keys |
| `/etc/ufw/` | Firewall configuration |
| `/etc/fail2ban/` | Fail2ban configuration |

The `/srv/nordlicht/backups/` directory is excluded from its own backup operation to prevent recursive backups.

## 3. Backup Directory Structure

The backup system uses the following directory structure:

```text
/srv/nordlicht/backups/
├── daily/
├── weekly/
└── logs/
```

Each successful backup is stored in a timestamped directory.

A `.backup-complete` marker file identifies successfully completed backup sets.

Backup directories and logs are restricted to root.

## 4. Backup Schedule

Two systemd timers automate the backup process.

| Backup Type | Schedule | Retention |
|---|---|---|
| Daily | Every day at 02:00 UTC | 7 backups |
| Weekly | Every Sunday at 03:00 UTC | 4 backups |

Both timers use `Persistent=true`, allowing missed scheduled executions to run after the system becomes available again.

## 5. Backup Script Features

The script `/usr/local/sbin/nordlicht/nordlicht-backup.sh` provides:

- Daily and weekly backup modes
- Timestamped backup directories
- Rsync archive mode
- Preservation of hard links, ACLs, extended attributes, ownership, and permissions
- Numeric user and group ID preservation
- Logging through `tee`
- Concurrent execution protection using `flock`
- Source directory validation
- Backup completion markers
- Removal of incomplete backups after detected failures
- Automatic retention management

The script runs with root privileges because some protected system configuration files must be backed up with their original metadata.

## 6. Backup Verification

Backup execution was tested manually in both daily and weekly modes.

The tests verified:

- Successful execution of the backup script
- Creation of timestamped backup directories
- Successful processing of configured source directories
- Creation of completion markers
- Backup size reporting
- Retention policy evaluation

The systemd timers were enabled and their scheduled execution times were verified.

## 7. Recovery Procedure

The backup solution supports file-level recovery.

A recovery operation should follow these steps:

1. Identify the required backup set.
2. Confirm that the backup contains the `.backup-complete` marker.
3. Identify the required file or directory.
4. Verify the destination path before restoring.
5. Restore the selected data while preserving permissions and ownership.
6. Verify the restored file or service.

Example of restoring a file using Rsync:

```bash
sudo rsync -aHAX --numeric-ids \
  /srv/nordlicht/backups/daily/BACKUP_DIRECTORY/var_www_nordlicht/ \
  /var/www/nordlicht/
```

Replace `BACKUP_DIRECTORY` with the actual backup directory name.

This example restores the backed-up website directory. The destination should be checked carefully before executing the command.

## 8. Security Considerations

The backup system includes sensitive configuration files, particularly SSH host keys.

Therefore:

- Backup directories are accessible only to root.
- Backup archives must not be committed to Git.
- Private keys and credentials must never be published.
- Backup storage should be protected from unauthorized access.
- Off-site or external backup replication should be considered for production environments.

## 9. Limitations

The implemented solution provides local backups on the same server.

It does not provide:

- Off-site backup replication
- Immutable backup storage
- Automated full-system recovery
- High-availability storage
- A complete disaster recovery environment

A production deployment should include an independent backup destination and regularly tested recovery procedures.

## 10. Conclusion

The backup infrastructure provides scheduled daily and weekly backups, retention management, execution logging, and file-level recovery capabilities.

It demonstrates practical backup administration and recovery planning for a Linux server environment.
