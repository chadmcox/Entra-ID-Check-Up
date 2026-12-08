<#PSScriptInfo
.VERSION 2026.12
.GUID 610f3343-88fd-4c7d-ba1a-7bfdc3a06196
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
Keep two cloud-only emergency accounts and drill them.
url: https://learn.microsoft.com/entra/identity/role-based-access-control/security-emergency-access
#>
<#
.SYNOPSIS
Keep two cloud-only emergency accounts and drill them (GAP-11)
.DESCRIPTION
Emergency access protects you from lockout. Needs -EmergencyAccountId.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: GroupMember.Read.All, RoleEligibilitySchedule.Read.Directory, RoleManagement.Read.Directory, User.Read.All, User.ReadBasic.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\GAP-11.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-11" @args; return }
$script:checks["GAP-11"] = {
    if ($EmergencyAccountId.Count -lt 2) { return New-Result "Skipped" "Provide two IDs with -EmergencyAccountId." }
    $good = @(Get-RoleUser $script:globalAdmin | Where-Object { $_.id -in $EmergencyAccountId -and -not $_.onPremisesSyncEnabled })
    New-Result $(if ($good.Count -ge 2) { "Review" } else { "Fail" }) "$($good.Count) cloud-only emergency Global Administrators. Confirm drill dates."
}
