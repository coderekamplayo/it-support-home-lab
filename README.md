# IT Support Home Lab & Incident Resolution Portfolio

Professional portfolio demonstrating Tier 1/2 technical support capabilities across Windows and Linux environments. This repository documents a VirtualBox-based home lab used to practice OS and network troubleshooting, PowerShell/Bash diagnostic automation, and full ticket lifecycle management—from intake and root-cause analysis through resolution and knowledge-base capture.

## Lab Architecture Summary

| Component | Detail |
|-----------|--------|
| Hypervisor | Oracle VirtualBox |
| Windows endpoint | Windows 10/11 Enterprise Workstation — `192.168.56.10` |
| Linux endpoint | Ubuntu Linux 22.04 LTS — `192.168.56.20` |
| Network | Host-Only Adapter `192.168.56.0/24`, gateway `192.168.56.1` |

Full environment notes: [lab-setup/environment-overview.md](lab-setup/environment-overview.md)

## Repository Layout

```
it-support-home-lab/
├── lab-setup/           # Architecture & environment documentation
├── tickets/             # Incident resolution logs
├── knowledge-base/      # Reusable SOP / KB articles
├── scripts/
│   ├── windows/         # PowerShell diagnostics
│   └── linux/           # Bash network diagnostics
└── screenshots/         # Optional evidence captures
```

## Ticket Index

| Ticket | Category | Summary | Status | Link |
|--------|----------|---------|--------|------|
| TKT-001 | Network / DNS | Client cannot resolve names due to unroutable static DNS | Resolved | [ticket-001-dns-misconfiguration.md](tickets/ticket-001-dns-misconfiguration.md) |
| TKT-002 | Printing / Services | Print jobs stuck in "Deleting - Printing" deadlock | Resolved | [ticket-002-stuck-print-queue.md](tickets/ticket-002-stuck-print-queue.md) |
| TKT-003 | Linux / Permissions | User denied write access to `/var/www/shared_logs` | Resolved | [ticket-003-file-permissions.md](tickets/ticket-003-file-permissions.md) |
| TKT-004 | Windows Services | `W32Time` stopped; time sync failing on workstations | Resolved | [ticket-004-stopped-service.md](tickets/ticket-004-stopped-service.md) |
| TKT-005 | Storage / Performance | App crashes from low free space on `C:` (4%) | Resolved | [ticket-005-low-disk-space.md](tickets/ticket-005-low-disk-space.md) |

## Automated Diagnostic Scripts

| Script | Platform | Purpose | Link |
|--------|----------|---------|------|
| `check-system-health.ps1` | Windows (PowerShell) | Disk free space, critical services (`Spooler`, `W32Time`, `LanmanServer`), network reachability to `8.8.8.8` | [scripts/windows/check-system-health.ps1](scripts/windows/check-system-health.ps1) |
| `network-diagnostics.sh` | Linux (Bash) | IPv4 addresses (`ip addr`), ICMP to `8.8.8.8`, DNS audit (`nslookup`) | [scripts/linux/network-diagnostics.sh](scripts/linux/network-diagnostics.sh) |

### Quick usage

**Windows (PowerShell):**

```powershell
cd scripts\windows
.\check-system-health.ps1
```

**Linux (Bash):**

```bash
cd scripts/linux
chmod +x network-diagnostics.sh
./network-diagnostics.sh
```

## Knowledge Base Index

| KB | Title | Link |
|----|-------|------|
| KB-001 | SOP - Client Domain Name Resolution Diagnostics | [kb-001-dns-troubleshooting.md](knowledge-base/kb-001-dns-troubleshooting.md) |
| KB-002 | SOP - Clearing Corrupted Windows Print Queue Deadlocks | [kb-002-print-spooler-reset.md](knowledge-base/kb-002-print-spooler-reset.md) |
| KB-003 | SOP - Linux File and Directory Access Management | [kb-003-linux-permissions.md](knowledge-base/kb-003-linux-permissions.md) |

## Skills Demonstrated

- Tier 1/2 incident triage and structured documentation
- Windows networking, services, printing, and storage remediation
- Linux permissions, ownership, and group-based access control
- PowerShell and Bash scripting for repeatable diagnostics
- Ticket lifecycle management with linked KB/SOP articles

## Privacy & Security Notice

This portfolio contains **only simulated lab scenarios and generic examples**. No sensitive corporate data, production credentials, customer PII, API keys, or proprietary infrastructure details are stored in this repository. All IP addresses, hostnames, and account names are home-lab or placeholder values.
