# Emergency (Break-Glass) Account Standard Operating Procedure

Every Entra ID tenant must maintain **two** cloud-only emergency access accounts (`*.onmicrosoft.com`) to prevent accidental tenant lockout from misconfigured Conditional Access policies or federated IdP outages.

## Configuration Standard

- **Naming**: Non-obvious naming (do not name them `breakglass1@...`).
- **Role**: Permanent Global Administrator (excluded from PIM activation requirements).
- **Conditional Access**: Members of `GRP-Entra-BreakGlass-Exclude`, which is explicitly excluded from all CA policies.
- **Authentication**: Two FIDO2 hardware security keys stored in separate physical safes, plus a 32-character split passphrase sealed in tamper-evident envelopes.
- **Alerting**: Azure Monitor Log Analytics Alert Rule on `SigninLogs` triggering SMS + Email to the Head of IT and SOC whenever either UPN logs in.

## Quarterly Verification

1. Sign in to one Break-Glass account during a scheduled test window.
2. Confirm the Azure Monitor alert fires within 5 minutes.
3. Verify the account is still excluded from any newly added Conditional Access policies.
4. Document the test date in the IT Security Register.
