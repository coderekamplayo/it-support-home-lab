# Ticket 002 — Stuck Print Queue

| Field | Value |
|-------|-------|
| **Ticket ID** | TKT-002 |
| **Category** | Printing / Windows Services |
| **Priority** | Medium |
| **Status** | Resolved |
| **Environment** | Windows 10/11 Enterprise Workstation (`192.168.56.10`) |
| **Related KB** | [kb-002-print-spooler-reset.md](../knowledge-base/kb-002-print-spooler-reset.md) |

## Issue

Print jobs are frozen in a **"Deleting - Printing"** state in Windows. Users cannot cancel jobs from the print queue UI, and new documents fail to print.

## Diagnostic Steps

1. Opened the printer queue from Settings → Printers & scanners (or Control Panel → Devices and Printers).
2. Observed multiple jobs stuck with status **"Deleting - Printing"**; Cancel / Restart actions had no effect.
3. Confirmed the Print Spooler service was running but jobs remained locked:
   ```powershell
   Get-Service Spooler
   ```
4. Determined jobs were stuck due to a file lock in the spool directory (`C:\Windows\System32\spool\PRINTERS`), commonly caused by corrupted `.SHD` / `.SPL` spool files.

## Root Cause

Corrupted or locked spooler shadow (`.SHD`) and spool (`.SPL`) files prevented the Print Spooler from completing or deleting jobs, leaving the queue in a deadlock state.

## Resolution

1. Stopped the Print Spooler service:
   ```powershell
   Stop-Service Spooler -Force
   ```
2. Cleared `.SHD` and `.SPL` files from the printers spool directory:
   ```powershell
   Remove-Item -Path "C:\Windows\System32\spool\PRINTERS\*" -Force -ErrorAction SilentlyContinue
   ```
3. Restarted the Print Spooler:
   ```powershell
   Start-Service Spooler
   ```
4. Submitted a test print job and confirmed the queue processed normally.

## Verification

- Print queue is empty and accepts new jobs.
- `Get-Service Spooler` reports **Running**.
- Ticket closed as **Resolved**.

## Lessons Learned

When GUI cancel actions fail, stop the Spooler, clear the `PRINTERS` spool folder, and restart the service. Avoid deleting the folder itself—only clear its contents.
