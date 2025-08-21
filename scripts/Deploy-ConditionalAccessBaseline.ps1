<#
.SYNOPSIS
    Deploys or updates Microsoft Entra ID Conditional Access JSON templates idempotently.
.DESCRIPTION
    Reads policy JSON definitions, injects the verified Break-Glass security group Object ID,
    and creates missing policies in Report-Only mode. Existing policies with matching displayName
    are skipped unless -UpdateExisting is specified.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
    Requires: Microsoft.Graph.Identity.SignIns
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param(
    [Parameter(Mandatory = $true)]
    [ValidateScript({ Test-Path $_ -PathType Container })]
    [string]$PolicyDirectory,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$')]
    [string]$BreakGlassGroupId,

    [switch]$UpdateExisting
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    throw "No active Microsoft Graph session found. Run Connect-MgGraph -Scopes 'Policy.ReadWrite.ConditionalAccess' first."
}

$existingPolicies = Get-MgIdentityConditionalAccessPolicy -All
$policyFiles = Get-ChildItem -Path $PolicyDirectory -Filter '*.json' | Sort-Object Name

foreach ($file in $policyFiles) {
    $rawJson = Get-Content -Path $file.FullName -Raw
    $injectedJson = $rawJson -replace 'REPLACE_WITH_BREAKGLASS_GROUP_ID', $BreakGlassGroupId
    $policyObj = $injectedJson | ConvertFrom-Json -AsHashtable

    $displayName = $policyObj.displayName
    $match = $existingPolicies | Where-Object { $_.DisplayName -eq $displayName }

    if ($match -and -not $UpdateExisting) {
        Write-Warning "Skipping '$displayName' (already exists with ID $($match.Id)). Use -UpdateExisting to overwrite."
        continue
    }

    if ($match -and $UpdateExisting) {
        if ($PSCmdlet.ShouldProcess($displayName, "Update existing Conditional Access policy")) {
            Update-MgIdentityConditionalAccessPolicy -ConditionalAccessPolicyId $match.Id -BodyParameter $policyObj
            Write-Output "[UPDATED] $displayName"
        }
    }
    else {
        if ($PSCmdlet.ShouldProcess($displayName, "Create Conditional Access policy in Report-Only mode")) {
            $created = New-MgIdentityConditionalAccessPolicy -BodyParameter $policyObj
            Write-Output "[CREATED] $displayName (ID: $($created.Id))"
        }
    }
}
