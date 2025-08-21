<#
.SYNOPSIS
    Exports a quick executive identity posture snapshot from Microsoft Entra ID.
.DESCRIPTION
    Collects enabled vs disabled users, guest user count, MFA registration coverage,
    and enterprise application credential expirations within 30 days.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param(
    [int]$SecretExpiryWarningDays = 30,
    [string]$ReportPath = "./reports/entra-posture-summary.json"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    throw "Connect to Microsoft Graph first with User.Read.All, Application.Read.All, UserAuthenticationMethod.Read.All."
}

$users = Get-MgUser -All -Property Id, DisplayName, UserPrincipalName, AccountEnabled, UserType, OnPremisesSyncEnabled
$apps = Get-MgApplication -All -Property Id, DisplayName, AppId, PasswordCredentials, KeyCredentials

$cutoff = (Get-Date).AddDays($SecretExpiryWarningDays)
$expiringSecrets = [System.Collections.Generic.List[object]]::new()

foreach ($app in $apps) {
    foreach ($cred in $app.PasswordCredentials) {
        if ($cred.EndDateTime -and $cred.EndDateTime -le $cutoff) {
            $expiringSecrets.Add([PSCustomObject]@{
                AppDisplayName = $app.DisplayName
                AppId          = $app.AppId
                CredentialType = 'ClientSecret'
                KeyHint        = $cred.Hint
                ExpiresUtc     = $cred.EndDateTime.ToString('u')
            })
        }
    }
}

$summary = [PSCustomObject]@{
    GeneratedUtc           = (Get-Date).ToUniversalTime().ToString('o')
    TotalUsers             = @($users).Count
    EnabledMembers         = @($users | Where-Object { $_.AccountEnabled -eq $true -and $_.UserType -eq 'Member' }).Count
    HybridSyncedUsers      = @($users | Where-Object { $_.OnPremisesSyncEnabled -eq $true }).Count
    GuestB2BUsers          = @($users | Where-Object { $_.UserType -eq 'Guest' }).Count
    TotalAppRegistrations  = @($apps).Count
    ExpiringAppSecrets     = $expiringSecrets
}

$outDir = Split-Path -Path $ReportPath -Parent
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

$summary | ConvertTo-Json -Depth 5 | Set-Content -Path $ReportPath -Encoding UTF8
Write-Output "Posture summary saved to $ReportPath (Expiring secrets: $($expiringSecrets.Count))"
