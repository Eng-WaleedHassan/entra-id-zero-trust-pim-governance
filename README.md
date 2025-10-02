# Microsoft Entra ID Zero Trust, PIM & Identity Governance Suite (SC-300)

Complete identity security baseline and PowerShell automation toolkit for **Microsoft Entra ID**, **Entra Connect (Hybrid Identity)**, **Conditional Access (8 Policies)**, **Privileged Identity Management (PIM)**, **Access Reviews**, **Identity Protection**, and **Break-Glass Emergency Governance**.

## Reference Architecture

![Entra ID Zero Trust Architecture](docs/images/architecture.png)

## Implementation Workflow

![Entra ID Rollout Flow](docs/images/deployment-flow.png)

## Conditional Access Baseline (8 Policies)

| Policy File | Scope | Control | Default State |
| :--- | :--- | :--- | :--- |
| `CA001-Require-MFA-All-Users.json` | All Users / All Apps | Require MFA | Report-Only |
| `CA002-Block-Legacy-Auth.json` | All Users / Legacy Clients | Block | Report-Only |
| `CA003-Require-Compliant-Device-Admins.json` | Privileged Roles | MFA + Compliant Device + 4h Sign-In Freq | Report-Only |
| `CA004-Risk-Based-SignIn-User.json` | High User Risk | MFA + Password Change | Report-Only |
| `CA005-BreakGlass-Exclusion-Standard.json` | B2B Guest Users | Require MFA | Report-Only |
| `CA006-Block-HighRisk-SignIns.json` | Medium/High Sign-In Risk | Require MFA | Report-Only |
| `CA007-Require-MFA-Azure-Management.json` | Azure Portal/CLI/ARM | Require MFA + 4h Session | Report-Only |
| `CA008-Block-Unsupported-Device-Platforms.json` | Unknown OS Platforms | Block | Report-Only |

## Quick Start

```powershell
Connect-MgGraph -Scopes "Policy.ReadWrite.ConditionalAccess", "RoleManagement.Read.Directory", "Directory.Read.All"

# 1. Stage all 8 Conditional Access policies in Report-Only mode (dry-run with -WhatIf first)
./scripts/Deploy-ConditionalAccessBaseline.ps1 -PolicyDirectory "./entra-id/conditional-access" -BreakGlassGroupId "<GUID>" -WhatIf

# 2. Audit standing vs PIM-eligible privileged role assignments
./scripts/Audit-PIM-And-PrivilegedRoles.ps1 -OutputCsv "./reports/pim-audit.csv"

# 3. Export overall identity posture & expiring Enterprise App secrets
./scripts/Export-EntraIdentityPosture.ps1 -SecretExpiryWarningDays 30
```

## Real-World Enterprise Context (Saudi Arabia & Egypt)

Enterprise Zero Trust identity transformation in Microsoft Entra ID for KSA/Egypt organizations: 8 Conditional Access JSON policies, Privileged Identity Management (PIM) JIT elevation, Entra Connect HA/Staging Mode, and Break-Glass SOP.

## Prerequisites & Target Environment

| Requirement | Specification |
|---|---|
| **Licenses** | Microsoft Entra ID P2 (required for PIM, Risk-based CA, Access Reviews) |
| **Safety** | 2x Cloud-only Break-Glass Global Admin accounts with FIDO2 keys excluded from CA |
| **Tooling** | PowerShell 7+ with `Microsoft.Graph` SDK (`Policy.ReadWrite.ConditionalAccess`) |
| **Ports** | TCP 443 outbound from Entra Connect server to `login.microsoftonline.com` |

## Quick-Start Implementation Steps

1. **Clone & Review Parameters:**
   ```bash
   git clone https://github.com/Eng-WaleedHassan/entra-id-zero-trust-pim-governance.git
   cd entra-id-zero-trust-pim-governance
   ```
2. **Run PowerShell Automation & Compliance Audits:**
   ```powershell
   .\scripts\Audit-PIM-And-PrivilegedRoles.ps1
   .\scripts\Deploy-ConditionalAccessBaseline.ps1
   .\scripts\Export-EntraIdentityPosture.ps1
   ```
3. **Import Policies, Queries & Dashboards:**
   Import `entra-id/conditional-access/CA001-Require-MFA-All-Users.json`, `entra-id/conditional-access/CA002-Block-Legacy-Auth.json` into Microsoft Sentinel / Defender XDR / Entra ID / Intune / Grafana and validate in Report-Only / Audit mode before enforcement.

## Post-Deployment Verification Commands

```bash
Get-MgIdentityConditionalAccessPolicy | Format-Table DisplayName, State
Use Entra ID 'What If' tool on test user + verify PIM activation requires MFA & justification
Get-ADSyncScheduler  # Confirm Delta Sync enabled and zero export errors
```

## Deployment Gotchas & Lessons Learned

- Exclude both cloud-only Break-Glass accounts by Object ID from every Conditional Access policy and verify their exclusion programmatically before flipping any new CA policy from Report-Only to On.

## KSA & Egypt Multi-Site Topology & IP Plan

![entra-id-zero-trust-pim-governance Topology](docs/images/topology-and-matrix.png)

## Enterprise IP Addressing & VLAN Allocation Plan (KSA & Egypt)

| Site / Segment | Subnet / CIDR | VLAN | Purpose & Security Zone |
|---|---|---|---|
| **Riyadh HQ — Core Servers & AD** | `10.10.10.0/24` | VLAN 10 | Domain Controllers, AD CS PKI, DNS/DHCP, Management |
| **Riyadh HQ — ERP & App Tier** | `10.10.20.0/24` | VLAN 20 | SQL Always On, VMware vCenter, ERP/SharePoint/RDS |
| **Riyadh HQ — Backup & Storage** | `10.10.30.0/24` | VLAN 30 | Veeam v12 Hardened Linux Immutable Repo, iSCSI/vSAN |
| **Cairo Operations / DR Site** | `10.20.10.0/24` | VLAN 10 | Cairo Local DC, Branch File Sync, Secondary Firewall |
| **Regional Branches (Jeddah/Dammam/Alex)** | `10.30.0.0/16` | VLAN 40 | Branch Users, POS/Kiosk, Branch Switching & Wi-Fi |
| **Azure UAE North Hub & Spokes** | `10.100.0.0/16` | Cloud VNet | GatewaySubnet, Azure Firewall, Private Endpoints, AVD |
| **Isolated OT / Medical IoT / Quarantine** | `10.90.0.0/24` | VLAN 90/999 | Zero-Trust Isolated Zone (No Direct Internet Egress) |


## Notion Workspace Integration

Import the bundled `notion/` folder (`notion/Notion-Project-Hub.md` + `notion/implementation-tasks.csv`) directly into **Notion** (*Settings → Import → Markdown & CSV*) for an interactive project hub and task board.

## Author, Services & Direct Contact

**Waleed Abdel Wanis Hassan Hassanin** — *Senior IT Infrastructure & Systems Engineer | Founder of ServaSpace*  
12+ years of hands-on enterprise experience across **Saudi Arabia (Riyadh — Council of Cooperative Societies, 2015–2024; Al Sabiqat Technical Consultant, 2024–Present)** and **Egypt (Cairo — Independent Senior Consultant & Founder of ServaSpace)**.

- **Personal CV & Portfolio Website:** [https://waleedhassan.servaspace.com](https://waleedhassan.servaspace.com) *(Official ATS Executive CV & PDF)*
- **Enterprise IT & Cloud Services:** [https://servaspace.com](https://servaspace.com)
- **WhatsApp (Primary):** [+20 103 7777 823](https://wa.me/201037777823)
- **WhatsApp (Secondary):** [+20 155 44 82 882](https://wa.me/201554482882)
- **LinkedIn:** [https://www.linkedin.com/in/Eng-WaleedHassan](https://www.linkedin.com/in/Eng-WaleedHassan)
- **GitHub:** [https://github.com/Eng-WaleedHassan](https://github.com/Eng-WaleedHassan)
- **Email:** [eng.waleedhassan12@gmail.com](mailto:eng.waleedhassan12@gmail.com)
- **Certifications:** Fortinet NSE 4 FortiOS (2026) | Microsoft SC-300, AZ-104, MD-102 (2026) | Cisco CCNP Enterprise | MCSE (Cloud, Productivity, SharePoint, Server) | MCSA | Veeam & VMware Enterprise Specialist
