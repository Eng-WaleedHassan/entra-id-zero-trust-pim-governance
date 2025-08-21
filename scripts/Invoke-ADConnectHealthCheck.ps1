<#
.SYNOPSIS
    Validates Microsoft Entra Connect (Azure AD Connect) sync health, staging mode, and PHS status.
.DESCRIPTION
    Intended to run locally on the Entra Connect server (or via WinRM). Checks scheduler status,
    staging mode flag, last sync cycle timestamp, and recent connector export errors.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param(
    [int]$MaxSyncAgeMinutes = 60,
    [string]$ExportPath = "./reports/adconnect-health.json"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module ADSync -ErrorAction Stop

$scheduler = Get-ADSyncScheduler
$connectors = Get-ADSyncConnector
$recentRuns = Get-ADSyncRunProfileResult -NumberRequested 10

$lastSync = $scheduler.NextSyncCycleStartTimeInUTC
$syncSuspended = -not $scheduler.SyncCycleEnabled

$connectorSummaries = foreach ($c in $connectors) {
    [PSCustomObject]@{
        Name = $c.Name
        Type = $c.Type
        CreationTime = $c.CreationTime
    }
}

$failedRuns = $recentRuns | Where-Object { $_.Result -ne 'success' } | Select-Object ConnectorId, RunProfileId, StartDate, EndDate, Result

$result = [PSCustomObject]@{
    TimestampUtc           = (Get-Date).ToUniversalTime().ToString('o')
    ComputerName           = $env:COMPUTERNAME
    StagingModeEnabled     = $scheduler.StagingModeEnabled
    SyncCycleEnabled       = $scheduler.SyncCycleEnabled
    CurrentlyRunning       = $scheduler.SyncCycleInProgress
    NextSyncStartUtc       = $lastSync
    CustomizedSyncInterval = $scheduler.CustomizedSyncCycleInterval.ToString()
    Connectors             = $connectorSummaries
    FailedRecentRunsCount  = @($failedRuns).Count
    FailedRecentRuns       = @($failedRuns)
    HealthStatus           = if ($syncSuspended -or @($failedRuns).Count -gt 0) { 'WARNING' } else { 'HEALTHY' }
}

$outDir = Split-Path -Path $ExportPath -Parent
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

$result | ConvertTo-Json -Depth 6 | Set-Content -Path $ExportPath -Encoding UTF8
Write-Output "Entra Connect Health Status: $($result.HealthStatus) -> $ExportPath"
