# Production Troubleshooting Notes

## 1. Users Prompted for MFA Repeatedly on Shared Windows Terminals
- **Cause**: Session persistence disabled on `CA003` or PRT (Primary Refresh Token) broken on Hybrid Entra Joined devices.
- **Check**: Run `dsregcmd /status` on the workstation. Confirm `AzureAdJoined : YES` and `AzureAdPrt : YES`.

## 2. Entra Connect Sync Stopped with `stopped-extension-dll-exception`
- **Cause**: Usually caused by a corrupted proxyAddresses attribute (whitespace or duplicate SMTP address) in on-prem AD.
- **Fix**: Run Microsoft IdFix against the target OU, strip trailing spaces, and re-run `Start-ADSyncSyncCycle -PolicyType Delta`.

## 3. Spoke VM Cannot Reach On-Premises Subnet After Peering
- **Check**: Confirm `allowGatewayTransit: true` on the Hub-to-Spoke peering and `useRemoteGateways: true` on Spoke-to-Hub. Verify the on-prem FortiGate/Cisco router has a static or BGP route for `10.21.0.0/16` pointing to the Azure VPN tunnel.
