# SOP - Linux File and Directory Access Management

| Field | Value |
|-------|-------|
| **KB ID** | KB-003 |
| **Category** | Linux / Access Control |
| **Audience** | Tier 1 / Tier 2 Support |
| **Related Ticket** | [ticket-003-file-permissions.md](../tickets/ticket-003-file-permissions.md) |

## Purpose

Explain and standardize remediation for Linux file/directory "Permission Denied" issues using `chmod`, `chown`, and `usermod`.

## Symptoms

- `Permission denied` when creating, editing, or deleting files.
- Shared application directories (e.g., `/var/www/...`) writable only by `root`.
- Users lack required group membership after account provisioning.

## Core Concepts

### Symbolic vs numeric permissions (`chmod`)

| Symbolic | Numeric | Meaning |
|----------|---------|---------|
| `rwx` | `7` | Read, write, execute |
| `rw-` | `6` | Read, write |
| `r-x` | `5` | Read, execute |
| `r--` | `4` | Read only |
| `---` | `0` | No permissions |

Permissions apply to three classes: **owner (u)**, **group (g)**, **others (o)**.

Examples:

```bash
# Symbolic: add group write
chmod g+w /path/to/dir

# Numeric: owner rwx, group rwx, others rx (common shared dir)
chmod 775 /path/to/dir

# Recursive apply
chmod -R 775 /path/to/dir
```

### Ownership (`chown`)

```bash
# Change owner and group
sudo chown user:group /path/to/file

# Change group only
sudo chown :sysadmin /path/to/dir

# Recursive group ownership for a shared tree
sudo chown -R :sysadmin /var/www/shared_logs
```

### Group assignment (`usermod`)

```bash
# Append user to a supplementary group (do not omit -a with -G)
sudo usermod -aG sysadmin <username>
```

User must start a new login session for group membership to take effect (`id` / `groups` to verify).

## Standard Shared-Directory Remediation

Use when multiple admins/apps need write access without world-writable (`777`) permissions:

```bash
# 1) Inspect current state
ls -ld /var/www/shared_logs

# 2) Ensure shared group exists (example)
sudo groupadd -f sysadmin

# 3) Add user to shared group
sudo usermod -aG sysadmin <username>

# 4) Assign directory group ownership
sudo chown -R :sysadmin /var/www/shared_logs

# 5) Enable group write
sudo chmod -R 775 /var/www/shared_logs

# 6) Verify
ls -ld /var/www/shared_logs
id <username>
```

## Diagnostic Checklist

1. Reproduce with the affected account: `touch /path/testfile`.
2. Inspect path permissions: `ls -ld /path` and parent directories.
3. Check ownership vs user/group: `id`, `groups`.
4. Confirm execute (`x`) bits on all parent directories for traversal.
5. Prefer group-based access over changing owner to each individual user.

## Security Notes

- Avoid `chmod 777` on production paths.
- Use least privilege: grant write to a dedicated group only.
- Document shared group naming conventions for the environment.

## References

- Ticket example: [TKT-003 File Permissions](../tickets/ticket-003-file-permissions.md)
