# SOP - Client Domain Name Resolution Diagnostics

| Field | Value |
|-------|-------|
| **KB ID** | KB-001 |
| **Category** | Network / DNS |
| **Audience** | Tier 1 / Tier 2 Support |
| **Related Ticket** | [ticket-001-dns-misconfiguration.md](../tickets/ticket-001-dns-misconfiguration.md) |

## Purpose

Provide a repeatable workflow for diagnosing and remediating client-side DNS failures when hosts cannot resolve internal or internet names.

## Symptoms

- Sites fail by hostname but may work by IP address.
- `ping` to a public IP (e.g., `8.8.8.8`) succeeds while browser/name lookups fail.
- `nslookup` times out or returns server failure.

## Prerequisites

- Access to the affected Windows workstation (local admin preferred for `netsh` reset).
- Ability to open an elevated Command Prompt or PowerShell session.

## Step-by-Step Workflow

### 1. Confirm Layer 3 connectivity

```powershell
ping 8.8.8.8
```

- **PASS:** Network path exists; focus on DNS.
- **FAIL:** Escalate to connectivity / gateway / NIC troubleshooting first.

### 2. Inspect adapter DNS configuration

```powershell
ipconfig /all
```

Review:

- IPv4 address and default gateway
- DNS Servers list (look for stale, unreachable, or incorrect static entries)

### 3. Test name resolution

```powershell
nslookup google.com
nslookup <internal-hostname>
```

Note which DNS server answered and whether queries fail.

### 4. Flush the DNS client resolver cache

```powershell
ipconfig /flushdns
```

Re-test with `nslookup` after flushing.

### 5. Reset the TCP/IP stack (if misconfiguration persists)

```powershell
netsh int ip reset
```

Restart the workstation after reset, then re-apply valid DHCP or approved static DNS settings.

### 6. Reconfigure DNS (remediation)

- Prefer **DHCP-assigned DNS** in environments that provide it.
- If static DNS is required, set only approved resolvers for the site/subnet.
- Avoid leftover addresses from previous networks (common after VPN, imaging, or lab moves).

### 7. Verify resolution and application access

```powershell
ipconfig /all
nslookup google.com
ipconfig /flushdns
```

Confirm browsers and internal portals resolve and load successfully.

## Escalation Criteria

Escalate to Tier 2 / Network when:

- Multiple clients fail DNS simultaneously (likely server or site-wide issue).
- Approved DNS servers are reachable but do not answer queries.
- Issues persist after client reset and correct DNS assignment.

## References

- Ticket example: [TKT-001 DNS Misconfiguration](../tickets/ticket-001-dns-misconfiguration.md)
- Linux companion checks: [network-diagnostics.sh](../scripts/linux/network-diagnostics.sh)
