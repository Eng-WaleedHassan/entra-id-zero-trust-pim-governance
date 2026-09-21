# Entra Connect Staging Server Cutover Runbook

Use this procedure when upgrading Microsoft Entra Connect or migrating from an aging Windows Server 2016/2019 sync box to a fresh Windows Server 2022 VM.

## Pre-Cutover Checklist

1. Export the active server configuration using `Get-ADSyncServerConfiguration -Path C:\Temp\ADC-Export`.
2. Install the same or newer Entra Connect build on the new server and **check Enable Staging Mode** during setup.
3. Import the exported JSON configuration on the staging server so OU filtering and custom sync rules match 1:1.
4. Run a full sync cycle on the staging server and inspect pending exports with `CSExport.exe` to confirm zero unexpected mass deletions.

## Cutover Sequence (Maintenance Window: 30 Minutes)

1. Open **Entra Connect** on the **OLD** server -> Configure Staging Mode -> **Enable Staging Mode**.
2. Wait for any in-flight sync cycle to finish (`Get-ADSyncScheduler | Select SyncCycleInProgress`).
3. Open **Entra Connect** on the **NEW** server -> Configure Staging Mode -> **Disable Staging Mode**.
4. Trigger a delta sync on the new active server: `Start-ADSyncSyncCycle -PolicyType Delta`.
5. Verify in Entra Admin Center -> Entra Connect Health that the new server reports a fresh sync timestamp within 5 minutes.
6. Leave the old server powered on in Staging Mode for 7 days as a warm fallback before decommissioning.
