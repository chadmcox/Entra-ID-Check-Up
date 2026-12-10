<#PSScriptInfo
.VERSION 2026.12
.GUID 39318e24-08ba-4e0b-bc65-8131febdf9e7
.AUTHOR Chad Cox
    https://blogs.technet.microsoft.com/chadcox/
    https://github.com/chadmcox
.COMPANYNAME
.COPYRIGHT This Sample Code is provided for the purpose of illustration only and is not
intended to be used in a production environment.  THIS SAMPLE CODE AND ANY
RELATED INFORMATION ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND, EITHER
EXPRESSED OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE IMPLIED WARRANTIES OF
MERCHANTABILITY AND/OR FITNESS FOR A PARTICULAR PURPOSE.  We grant You a
nonexclusive, royalty-free right to use and modify the Sample Code and to
reproduce and distribute the object code form of the Sample Code, provided
that You agree: (i) to not use Our name, logo, or trademarks to market Your
software product in which the Sample Code is embedded; (ii) to include a valid
copyright notice on Your software product in which the Sample Code is embedded;
and (iii) to indemnify, hold harmless, and defend Us and Our suppliers from and
against any claims or lawsuits, including attorneys` fees, that arise or result
from the use or distribution of the Sample Code..
.description
Exclude emergency accounts from blocking policies.
url: https://learn.microsoft.com/entra/identity/role-based-access-control/security-emergency-access
#>
<#
.SYNOPSIS
Exclude emergency accounts from blocking policies (EID-118)
.DESCRIPTION
A mistaken policy or outage could otherwise lock out every admin. Needs -EmergencyAccountId. Exclusion through a group counts.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Policy.Read.All GroupMember.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-118.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-118" @args; return }
$script:checks["EID-118"] = {
    if (-not $EmergencyAccountId.Count) { return New-Result "Skipped" "Provide -EmergencyAccountId." }
    # Excluded directly or through a group (nested groups count).
    Test-None (Get-Policy | Where-Object {
        $p = $_
        $excluded = @($p.conditions.users.excludeUsers) + @($p.conditions.users.excludeGroups | ForEach-Object { Get-GroupUserId $_ })
        ((Test-AllUsers $p) -or (Test-Grant $p "block")) -and ($EmergencyAccountId | Where-Object { $_ -notin $excluded })
    }) "Review"
}
