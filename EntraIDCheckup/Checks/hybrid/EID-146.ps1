<#PSScriptInfo
.VERSION 2026.12
.GUID bd039ad9-66a3-411f-83d8-3ded14831589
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
Check where sync accounts sign in from.
url: https://learn.microsoft.com/entra/architecture/security-operations-infrastructure
#>
<#
.SYNOPSIS
Check where sync accounts sign in from (EID-146)
.DESCRIPTION
Unknown source addresses point to a stolen credential. This lists sync accounts that signed in from more than one address over 7 days.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: GroupMember.Read.All Organization.Read.All RoleEligibilitySchedule.Read.Directory RoleManagement.Read.Directory User.Read.All User.ReadBasic.All AuditLog.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-146.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-146" @args; return }
$script:checks["EID-146"] = {
    if (-not (Test-Hybrid)) { return Skip-Cloud }
    Test-None (Get-SyncUser | ForEach-Object { $u = $_; $ip = @(Get-SignIn "userId eq '$($u.id)' and (signInEventTypes/any(t: t eq 'interactiveUser' or t eq 'nonInteractiveUser'))" 7 | ForEach-Object { $_.ipAddress } | Sort-Object -Unique); if ($ip.Count -gt 1) { "$($u.userPrincipalName): $($ip -join ', ')" } }) "Review"
}
