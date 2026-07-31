<#
.SYNOPSIS
    Production-grade local system health diagnostic for Windows workstations.

.DESCRIPTION
    Checks disk free space, critical Windows services, and network reachability.
    Designed for Tier 1/2 IT support home-lab and help desk triage.

.NOTES
    Run in an elevated PowerShell session when service checks require privileges.
#>

[CmdletBinding()]
param()

$ErrorActionPreference = 'Continue'

function Write-Section {
    param([string]$Title)
    Write-Host ''
    Write-Host ('=' * 60) -ForegroundColor Cyan
    Write-Host "  $Title" -ForegroundColor Cyan
    Write-Host ('=' * 60) -ForegroundColor Cyan
}

function Write-Pass {
    param([string]$Message)
    Write-Host "[PASS] $Message" -ForegroundColor Green
}

function Write-Fail {
    param([string]$Message)
    Write-Host "[FAIL] $Message" -ForegroundColor Red
}

function Write-Warn {
    param([string]$Message)
    Write-Host "[WARN] $Message" -ForegroundColor Yellow
}

function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Gray
}

# ---------------------------------------------------------------------------
# Header
# ---------------------------------------------------------------------------
Write-Host ''
Write-Host 'Windows System Health Check' -ForegroundColor White
Write-Host ("Hostname : {0}" -f $env:COMPUTERNAME) -ForegroundColor White
Write-Host ("Timestamp: {0}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')) -ForegroundColor White

# ---------------------------------------------------------------------------
# 1. Local storage drive space
# ---------------------------------------------------------------------------
Write-Section 'Disk Space'

$diskResults = @()
$drives = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=3" -ErrorAction SilentlyContinue

if (-not $drives) {
    Write-Fail 'Unable to query logical disks (Win32_LogicalDisk).'
} else {
    foreach ($drive in $drives) {
        $totalBytes = [double]$drive.Size
        $freeBytes  = [double]$drive.FreeSpace

        if ($totalBytes -le 0) {
            Write-Warn ("Drive {0}: size unavailable; skipping." -f $drive.DeviceID)
            continue
        }

        $freePercent = [math]::Round(($freeBytes / $totalBytes) * 100, 2)
        $freeGB      = [math]::Round($freeBytes / 1GB, 2)
        $totalGB     = [math]::Round($totalBytes / 1GB, 2)
        $usedPercent = [math]::Round(100 - $freePercent, 2)

        Write-Info ("Drive {0}: {1} GB free of {2} GB ({3}% free / {4}% used)" -f `
            $drive.DeviceID, $freeGB, $totalGB, $freePercent, $usedPercent)

        if ($freePercent -lt 10) {
            Write-Warn ("Drive {0}: free space below 10% threshold ({1}%)." -f $drive.DeviceID, $freePercent)
            $diskResults += [pscustomobject]@{ Drive = $drive.DeviceID; Status = 'WARN'; FreePercent = $freePercent }
        } else {
            Write-Pass ("Drive {0}: free space OK ({1}%)." -f $drive.DeviceID, $freePercent)
            $diskResults += [pscustomobject]@{ Drive = $drive.DeviceID; Status = 'PASS'; FreePercent = $freePercent }
        }
    }
}

# ---------------------------------------------------------------------------
# 2. Critical system services
# ---------------------------------------------------------------------------
Write-Section 'Critical Services'

$criticalServices = @('Spooler', 'W32Time', 'LanmanServer')
$serviceResults   = @()

foreach ($serviceName in $criticalServices) {
    $svc = Get-Service -Name $serviceName -ErrorAction SilentlyContinue

    if (-not $svc) {
        Write-Fail ("Service '{0}' not found on this system." -f $serviceName)
        $serviceResults += [pscustomobject]@{ Name = $serviceName; Status = 'FAIL'; State = 'NotFound' }
        continue
    }

    $state = $svc.Status.ToString()
    Write-Info ("Service '{0}': Status={1}, StartType={2}" -f $svc.Name, $state, $svc.StartType)

    if ($svc.Status -eq 'Running') {
        Write-Pass ("Service '{0}' is running." -f $svc.Name)
        $serviceResults += [pscustomobject]@{ Name = $svc.Name; Status = 'PASS'; State = $state }
    } else {
        Write-Fail ("Service '{0}' is not running (current state: {1})." -f $svc.Name, $state)
        $serviceResults += [pscustomobject]@{ Name = $svc.Name; Status = 'FAIL'; State = $state }
    }
}

# ---------------------------------------------------------------------------
# 3. Layer 3/4 network reachability (public DNS)
# ---------------------------------------------------------------------------
Write-Section 'Network Reachability'

$targetHost = '8.8.8.8'
$networkStatus = 'FAIL'

try {
    $ping = Test-Connection -ComputerName $targetHost -Count 2 -Quiet -ErrorAction Stop
    if ($ping) {
        Write-Pass ("Test-Connection to {0}: PASS (ICMP reply received)." -f $targetHost)
        $networkStatus = 'PASS'
    } else {
        Write-Fail ("Test-Connection to {0}: FAIL (no reply)." -f $targetHost)
    }
} catch {
    Write-Fail ("Test-Connection to {0}: FAIL ({1})." -f $targetHost, $_.Exception.Message)
}

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
Write-Section 'Summary Report'

$diskWarnCount    = @($diskResults | Where-Object { $_.Status -eq 'WARN' }).Count
$serviceFailCount = @($serviceResults | Where-Object { $_.Status -eq 'FAIL' }).Count

Write-Host ("Disk checks     : {0} drive(s) scanned, {1} warning(s)" -f $diskResults.Count, $diskWarnCount)
Write-Host ("Service checks  : {0} critical service(s), {1} failure(s)" -f $serviceResults.Count, $serviceFailCount)
Write-Host ("Network check   : {0} -> {1}" -f $targetHost, $networkStatus)

if ($diskWarnCount -eq 0 -and $serviceFailCount -eq 0 -and $networkStatus -eq 'PASS') {
    Write-Host ''
    Write-Host 'Overall health : HEALTHY' -ForegroundColor Green
    exit 0
} else {
    Write-Host ''
    Write-Host 'Overall health : ATTENTION REQUIRED' -ForegroundColor Yellow
    exit 1
}
