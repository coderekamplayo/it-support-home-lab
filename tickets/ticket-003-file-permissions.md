# Ticket 003 — File Permissions (Linux)

| Field | Value |
|-------|-------|
| **Ticket ID** | TKT-003 |
| **Category** | Linux / Access Control |
| **Priority** | Medium |
| **Status** | Resolved |
| **Environment** | Ubuntu Linux 22.04 LTS (`192.168.56.20`) |
| **Related KB** | [kb-003-linux-permissions.md](../knowledge-base/kb-003-linux-permissions.md) |

## Issue

Ubuntu Linux user is unable to write to `/var/www/shared_logs`. Attempts to create or update log files return **"Permission Denied"**.

## Diagnostic Steps

1. Confirmed the target path exists and inspected permissions:
   ```bash
   ls -ld /var/www/shared_logs
   ```
   **Result:** Directory owned by `root:root` with mode `755` (`drwxr-xr-x`).

2. Identified the requesting account and group memberships:
   ```bash
   id
   groups
   ```
   **Result:** User was not a member of a shared administrative/write group with rights on the directory.

3. Attempted a write as the affected user:
   ```bash
   touch /var/www/shared_logs/test.log
   ```
   **Result:** `Permission denied` — owner-only write with `755` and `root` ownership blocks non-root writers.

## Root Cause

`/var/www/shared_logs` was owned by `root:root` with mode `755`, allowing other users to read/execute the directory path but not write. The user lacked membership in a group granted write access.

## Resolution

1. Added the user to the `sysadmin` group:
   ```bash
   sudo usermod -aG sysadmin <username>
   ```
2. Updated directory group ownership:
   ```bash
   sudo chown -R :sysadmin /var/www/shared_logs
   ```
3. Set group write permissions on the directory tree:
   ```bash
   sudo chmod -R 775 /var/www/shared_logs
   ```
4. Instructed the user to log out/in (or open a new session) so the new group membership takes effect.

## Verification

- `ls -ld /var/www/shared_logs` shows group `sysadmin` and mode `775`.
- User can create files under `/var/www/shared_logs` without elevation.
- Ticket closed as **Resolved**.

## Lessons Learned

Prefer group-based ownership (`chown :group` + `chmod 775`) for shared directories instead of opening world-writable permissions (`777`).
