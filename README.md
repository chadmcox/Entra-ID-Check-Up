# Entra ID Checkup

Read-only security and operational checkup for Microsoft Entra ID, as a PowerShell module.

**Status:** draft 0.1.0 (Tue Dec 8, 2026). Tested with fake Graph data on PowerShell 7 and Windows PowerShell 5.1, and all 134 reference links opened. **Not yet run against a tenant.** Not published to the PowerShell Gallery.

## Run

```powershell
Import-Module .\EntraIDCheckup\EntraIDCheckup.psd1
Get-EntraIDCheck                                                   # list checks, no sign-in
Invoke-EntraIDCheckup -RunPath C:\Temp\Checkup                     # everything; asks which cloud
Invoke-EntraIDCheckup -Environment USGov -Object agent-identities  # one object type
.\EntraIDCheckup\Checks\cross-tenant-access\XTAP-01.ps1            # one check
```

Output in the run folder: `report.html` and `results.csv`. After a reboot or failure, run the same command again.
The run folder holds tenant data. Protect it and delete it when finished.

## What's included

274 items: 234 automated, the rest report `Manual`.

| Prefix | Area |
| --- | --- |
| `EID` | Core Entra ID findings: identity, access, applications, hybrid, logs and licensing |
| `AGT` | Agent identities and blueprints |
| `XTAP` | Cross-tenant access |
| `GAP` | Authentication, Conditional Access, privileged access, applications, devices and tenant settings |

## Each finding

Every item has a plain title, why it matters, the action to take and a Microsoft Learn link. Baseline IDs (CISA SCuBA, CIS, DISA STIG, NIST 800-53) come from this project's own mapping and haven't been checked one by one.

## Requirements

| Item | Detail |
| --- | --- |
| Module | [Microsoft.Graph.Authentication](https://learn.microsoft.com/powershell/microsoftgraph/authentication-commands) |
| Permissions | Read-only delegated Graph scopes. Sign-in asks only for what the selected checks need (`Scopes` column in `catalog.csv`) |
| Optional parts | `-SkipSignInData`, `-SkipIdentityProtection`, `-SkipGovernance`, `-SkipAgentIdentity` leave out checks and their permissions |
| Role | [Global Reader](https://learn.microsoft.com/entra/identity/role-based-access-control/permissions-reference#global-reader) covers most reads. Not verified for every call |
| Licensing | Some data needs Entra ID P1 or P2, ID Governance, or agent identity features |
| Clouds | Global (includes GCC), USGov (GCC High), USGovDoD. Only Global parameter handling has been tested |
| API | Graph beta, which [Microsoft doesn't support for production use](https://learn.microsoft.com/graph/versioning-and-support) |

## Limits

- `Review` needs a person. `Pass` means the tested setting matched; it is not a compliance attestation.
- A failed read shows `Error`, never `Pass`.
- Per-object lookups inside a check are not checkpointed.
- Large tenants: users and groups are loaded into memory. Not load tested.

## Layout

| Path | Contents |
| --- | --- |
| `EntraIDCheckup/Public` | `Invoke-EntraIDCheckup`, `Get-EntraIDCheck` |
| `EntraIDCheckup/Private` | Graph access, resume and helper functions |
| `EntraIDCheckup/Checks/<object>` | One file per check |
| `EntraIDCheckup/catalog.csv` | ID, severity, title, description, action, Microsoft Learn reference, baselines, Graph scopes |
| `tests/Test-MockRun.ps1` | Run in a new session; uses fake Graph data and no sign-in |
| `tests/Test-CheckLogic.ps1` | Run in a new session; checks the status and evidence of the changed checks (EID-065, 066, 068, 061, 197, XTAP-31 and the Conditional Access report-only note) against small fake scenarios |

## Related

- [maester-entra-id-checkup-pack](https://github.com/chadmcox/maester-entra-id-checkup-pack): the same checkup as a Maester pack.
- [Copilot](https://github.com/chadmcox/Copilot): skills that run an Entra ID checkup from Copilot.
