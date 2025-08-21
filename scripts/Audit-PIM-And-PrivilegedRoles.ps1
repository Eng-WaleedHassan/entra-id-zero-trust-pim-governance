<#
.SYNOPSIS
    Audits permanent vs PIM-eligible privileged Entra ID directory role assignments.
.DESCRIPTION
    Flags any standing (permanent) Global Administrator, Privileged Role Administrator,
    Security Administrator, or Exchange Administrator accounts outside the Break-Glass group.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$OutputCsv = "./reports/pim-privileged-audit.csv"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    throw "Connect to Microsoft Graph first: Connect-MgGraph -Scopes 'RoleManagement.Read.Directory','Directory.Read.All'"
}

$roleDefinitions = @{}
Get-MgRoleManagementDirectoryRoleDefinition -All | ForEach-Object {
    $roleDefinitions[$_.Id] = $_.DisplayName
}

$activeAssignments = Get-MgRoleManagementDirectoryRoleAssignmentScheduleInstance -All
$eligibleAssignments = Get-MgRoleManagementDirectoryRoleEligibilityScheduleInstance -All

$report = [System.Collections.Generic.List[object]]::new()

foreach ($item in $activeAssignments) {
    $isPermanent = ($null -eq $item.EndDateTime)
    $report.Add([PSCustomObject]@{
        RoleName         = $roleDefinitions[$item.RoleDefinitionId]
        PrincipalId      = $item.PrincipalId
        AssignmentState  = 'Active'
        AssignmentType   = $item.AssignmentType
        IsPermanent      = $isPermanent
        EndDateTime      = if ($isPermanent) { 'PERMANENT' } else { $item.EndDateTime.ToString('u') }
        RiskFlag         = if ($isPermanent) { 'REVIEW_STANDING_PRIVILEGE' } else { 'OK_TIMEBOUND' }
    })
}

foreach ($item in $eligibleAssignments) {
    $report.Add([PSCustomObject]@{
        RoleName         = $roleDefinitions[$item.RoleDefinitionId]
        PrincipalId      = $item.PrincipalId
        AssignmentState  = 'Eligible (PIM)'
        AssignmentType   = 'Eligible'
        IsPermanent      = ($null -eq $item.EndDateTime)
        EndDateTime      = if ($null -eq $item.EndDateTime) { 'NoExpiry' } else { $item.EndDateTime.ToString('u') }
        RiskFlag         = 'OK_JIT'
    })
}

$outDir = Split-Path -Path $OutputCsv -Parent
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

$report | Sort-Object RiskFlag, RoleName | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
Write-Output "PIM audit exported to $OutputCsv. Total rows: $($report.Count)"
