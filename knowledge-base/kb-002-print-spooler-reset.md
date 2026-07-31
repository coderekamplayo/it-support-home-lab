# SOP - Clearing Corrupted Windows Print Queue Deadlocks

| Field | Value |
|-------|-------|
| **KB ID** | KB-002 |
| **Category** | Printing / Windows Services |
| **Audience** | Tier 1 / Tier 2 Support |
| **Related Ticket** | [ticket-002-stuck-print-queue.md](../tickets/ticket-002-stuck-print-queue.md) |

## Purpose

Safely clear stuck Windows print jobs caused by corrupted or locked spool files when the GUI print queue cannot cancel documents.

## Symptoms

- Jobs stuck in **"Deleting - Printing"** or **"Error - Printing"**.
- Cancel / Restart from the queue has no effect.
- New print jobs do not process.

## Prerequisites

- Local administrator rights on the Windows workstation.
- Elevated PowerShell session.
- User should save work; active print jobs in the queue will be removed.

## Step-by-Step Workflow

### 1. Confirm the Print Spooler state

```powershell
Get-Service Spooler
```

### 2. Stop the Print Spooler

```powershell
Stop-Service -Name Spooler -Force
```

Verify:

```powershell
Get-Service Spooler
```

Status should be **Stopped**.

### 3. Clear the PRINTERS spool directory

Remove spool shadow and spool files only (do not delete the folder itself):

```powershell
Remove-Item -Path "C:\Windows\System32\spool\PRINTERS\*" -Force -ErrorAction SilentlyContinue
```

Common file types cleared:

- `.SPL` — spool data
- `.SHD` — shadow/job metadata

Optional confirmation that the folder is empty:

```powershell
Get-ChildItem "C:\Windows\System32\spool\PRINTERS"
```

### 4. Restart the Print Spooler

```powershell
Start-Service -Name Spooler
Get-Service Spooler
```

Status should be **Running**.

### 5. Validate with a test print

1. Open the printer queue and confirm it is empty.
2. Print a test page or a short document.
3. Confirm the job completes and clears from the queue.

## One-liner recovery sequence

```powershell
Stop-Service Spooler -Force; Remove-Item "C:\Windows\System32\spool\PRINTERS\*" -Force -ErrorAction SilentlyContinue; Start-Service Spooler; Get-Service Spooler
```

## Notes & Cautions

- Clearing the spool folder deletes pending jobs for all local printers on that machine.
- If the spooler fails to start after cleanup, check Event Viewer → Windows Logs → System for Spooler errors and printer driver issues.
- Recurring deadlocks may indicate a faulty printer driver or a failing local/network printer—escalate for driver reinstall.

## References

- Ticket example: [TKT-002 Stuck Print Queue](../tickets/ticket-002-stuck-print-queue.md)
- Health script service check: [check-system-health.ps1](../scripts/windows/check-system-health.ps1)
