# Ticket 005 — Low Disk Space

| Field | Value |
|-------|-------|
| **Ticket ID** | TKT-005 |
| **Category** | Storage / Performance |
| **Priority** | High |
| **Status** | Resolved |
| **Environment** | Windows 10/11 Enterprise Workstation (`192.168.56.10`) |
| **Related Script** | [check-system-health.ps1](../scripts/windows/check-system-health.ps1) |

## Issue

Application is crashing due to insufficient storage space on the `C:` drive. Users report save failures, update errors, and unstable desktop applications.

## Diagnostic Steps

1. Ran the lab Windows health diagnostic:
   ```powershell
   .\scripts\windows\check-system-health.ps1
   ```
   **Result:** Disk free space on `C:` reported at **4%** — below the 10% warning threshold.

2. Confirmed drive capacity in File Explorer / Disk Management and noted heavy use of temporary files and Windows Update cache.

3. Identified reclaimable space in:
   - User and system `temp` directories
   - Windows Update download/cache remnants
   - Storage Sense / Disk Cleanup candidates

## Root Cause

The system volume (`C:`) had dropped to approximately 4% free space, leaving insufficient room for application scratch files, updates, and normal OS operation.

## Resolution

1. Ran Windows Storage Sense and/or Disk Cleanup (`cleanmgr`) to remove temporary and system junk files.
2. Cleared user/system temporary directories and old Windows Update caches (via Disk Cleanup “Windows Update Cleanup” / Storage Sense policies as applicable).
3. Freed approximately **25 GB** on `C:`.
4. Re-ran the health script to confirm free space returned above the warning threshold.

## Verification

- `check-system-health.ps1` reports free space above 10% on `C:`.
- Affected application launches and saves successfully.
- Ticket closed as **Resolved**.

## Lessons Learned

Automate free-space thresholds in health scripts so Tier 1 can detect low disk conditions before applications crash. Combine Storage Sense with targeted temp/update cache cleanup for fast recovery.
