# Ticket 004 — Stopped Time Synchronization Service

| Field | Value |
|-------|-------|
| **Ticket ID** | TKT-004 |
| **Category** | Windows Services / Time Sync |
| **Priority** | High |
| **Status** | Resolved |
| **Environment** | Windows 10/11 Enterprise Workstation (`192.168.56.10`) |
| **Related Script** | [check-system-health.ps1](../scripts/windows/check-system-health.ps1) |

## Issue

Local time synchronization is failing across network workstations. Users report incorrect system clocks, authentication anomalies, and certificate/Kerberos-related warnings consistent with clock skew.

## Diagnostic Steps

1. Inspected the Windows Time service:
   ```powershell
   Get-Service W32Time
   ```
   **Result:** Service was **Stopped** and startup type was set to **Manual**.

2. Cross-checked with the lab health script:
   ```powershell
   .\scripts\windows\check-system-health.ps1
   ```
   **Result:** Critical service check flagged `W32Time` as not running.

3. Reviewed time status (optional confirmation):
   ```powershell
   w32tm /query /status
   ```
   **Result:** Sync indicators unavailable or stale while the service remained stopped.

## Root Cause

`W32Time` was not configured to start automatically and was in a stopped state, preventing workstations from maintaining synchronized system time across the network.

## Resolution

1. Set the service startup type to Automatic:
   ```powershell
   Set-Service -Name W32Time -StartupType Automatic
   ```
2. Started the Windows Time service:
   ```powershell
   Start-Service W32Time
   ```
3. Forced a clock resynchronization:
   ```powershell
   w32tm /resync
   ```

## Verification

- `Get-Service W32Time` reports **Running** with **Automatic** startup.
- `w32tm /resync` completes successfully.
- System clock aligns with expected network time source.
- Ticket closed as **Resolved**.

## Lessons Learned

Treat `W32Time` as a critical service in enterprise workstations. Include it in routine health checks so Manual/Stopped configurations are caught before auth and certificate issues escalate.
