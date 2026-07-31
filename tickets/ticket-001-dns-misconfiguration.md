# Ticket 001 — DNS Misconfiguration

| Field | Value |
|-------|-------|
| **Ticket ID** | TKT-001 |
| **Category** | Network / DNS |
| **Priority** | High |
| **Status** | Resolved |
| **Environment** | Windows 10/11 Enterprise Workstation (`192.168.56.10`) |
| **Related KB** | [kb-001-dns-troubleshooting.md](../knowledge-base/kb-001-dns-troubleshooting.md) |

## Issue

Client cannot reach internal domain portals or internet resources by hostname. Browser requests hang or return DNS-related errors; some users report that numeric IP access works intermittently while name-based URLs fail.

## Diagnostic Steps

1. Verified Layer 3 connectivity:
   ```powershell
   ping 8.8.8.8
   ```
   **Result:** Succeeded — ICMP replies received. Path to the internet was available.

2. Tested DNS name resolution:
   ```powershell
   nslookup google.com
   nslookup intranet.contoso.local
   ```
   **Result:** Failed — queries timed out or returned non-authoritative / server failure responses.

3. Inspected full adapter configuration:
   ```powershell
   ipconfig /all
   ```
   **Result:** Discovered an unroutable static DNS address configured on the NIC: `192.168.1.250` (outside the Host-Only `192.168.56.0/24` lab subnet and unreachable from the client).

## Root Cause

The workstation was configured with a stale/static DNS server address (`192.168.1.250`) that was not reachable on the lab Host-Only network, causing hostname resolution to fail while raw IP connectivity remained intact.

## Resolution

1. Reconfigured the network adapter to obtain DNS via DHCP (or set a valid DNS server for the lab environment).
2. Flushed the local DNS client cache:
   ```powershell
   ipconfig /flushdns
   ```
3. Re-tested name resolution and verified internal portal / internet site access by hostname.

## Verification

- `nslookup google.com` returns a valid A record.
- Internal domain portals load successfully in the browser.
- Ticket closed as **Resolved**.

## Lessons Learned

When ping to a public IP succeeds but hostname access fails, prioritize DNS configuration (`ipconfig /all`, `nslookup`) before escalating as a wider network outage.
