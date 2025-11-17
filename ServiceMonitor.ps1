<#
.SYNOPSIS
  Shows running services with CPU / Memory usage and logs the result.

.DESCRIPTION
  - Gets all running services
  - Uses WMI to map services to their processes
  - Collects CPU, Memory (MB) and PID
  - Sorts by highest memory usage
  - Supports -Top parameter
  - Saves output to a log file with timestamp
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [int]$Top
)

# Create timestamp
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$logFile   = "ServiceReport_$timestamp.txt"

Write-Verbose "Getting services..."

# 1. Get all running services
$services = Get-Service | Where-Object { $_.Status -eq "Running" }

# Will store our results
$results = @()

foreach ($svc in $services) {

    # 2. Get WMI details to find ProcessId
    $wmi = Get-WmiObject -Class Win32_Service -Filter "Name='$($svc.Name)'" -ErrorAction SilentlyContinue
    if (-not $wmi) { continue }

    $processId = $wmi.ProcessId
    if ($processId -eq 0) { continue }

    # 3. Get process information
    $proc = Get-Process -Id $processId -ErrorAction SilentlyContinue
    if (-not $proc) { continue }

    $cpu = $proc.CPU
    $memMB = [math]::Round($proc.WorkingSet64 / 1MB, 2)

    # Build object
    $obj = [PSCustomObject]@{
        ServiceName = $svc.Name
        CPU         = $cpu
        MemoryMB    = $memMB
        ProcessId   = $processId
    }

    $results += $obj
}

# 4. Sort highest usage first
$sorted = $results | Sort-Object MemoryMB, CPU -Descending

# 6. Apply -Top X if used
if ($Top -gt 0) {
    $sorted = $sorted | Select-Object -First $Top
}

# 5. Save to logfile
$sorted |
    Format-Table -AutoSize |
    Out-File $logFile -Encoding utf8

Write-Host "Report saved to: $logFile" -ForegroundColor Cyan

# 10. Show table in console
$sorted | Format-Table -AutoSize
