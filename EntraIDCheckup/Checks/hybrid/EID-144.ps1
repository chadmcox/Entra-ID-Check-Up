<#PSScriptInfo
.VERSION 2026.12
.GUID d470ce76-75c4-44dd-bc46-1592ce3fe45c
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
Check what sync accounts are accessing.
url: https://learn.microsoft.com/entra/identity/hybrid/connect/reference-connect-accounts-permissions
#>
<#
.SYNOPSIS
Check what sync accounts are accessing (EID-144)
.DESCRIPTION
Directory sync accounts should only talk to sync services. This lists the other apps they signed in to over 7 days.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: GroupMember.Read.All Organization.Read.All RoleEligibilitySchedule.Read.Directory RoleManagement.Read.Directory User.Read.All User.ReadBasic.All AuditLog.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-144.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-144" @args; return }
$script:checks["EID-144"] = {
    if (-not (Test-Hybrid)) { return Skip-Cloud }
    # Microsoft Entra Connect sync app IDs, from the original assessment.
    $syncApp = "cb1056e2-e479-49de-ae31-7812af012ed8", "6bf85cfa-ac8a-4be5-b5de-425a0d0dc016"
    Test-None (Get-SyncUser | ForEach-Object { $u = $_; Get-SignIn "userId eq '$($u.id)' and (signInEventTypes/any(t: t eq 'interactiveUser' or t eq 'nonInteractiveUser'))" 7 | Where-Object { $_.appId -notin $syncApp } | ForEach-Object { "$($u.userPrincipalName) to $($_.appDisplayName)" } } | Sort-Object -Unique)
}
