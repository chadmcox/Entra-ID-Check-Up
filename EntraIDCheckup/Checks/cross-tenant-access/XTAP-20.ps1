<#PSScriptInfo
.VERSION 2026.12
.GUID d329848b-b49d-4760-88b0-4f847a3e6d6c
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
Allow inbound user sync only from intended tenants.
url: https://learn.microsoft.com/entra/identity/multi-tenant-organizations/cross-tenant-synchronization-overview
#>
<#
.SYNOPSIS
Control inbound group sync (XTAP-20)
.DESCRIPTION
A source tenant can create groups in yours. Synced role-assignable groups can bring privileged access.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Policy.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\XTAP-20.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-20" @args; return }
# Partners whose sync policy allows inbound group sync (groupSyncInbound.isSyncAllowed, beta). Not approved with -ApprovedPartnerTenantId: Fail; no approved list given: Review.
# Role-enabled group sync (preview, Nov 2026) has no documented Graph property yet, so it isn't read here.
$script:checks["XTAP-20"] = { Test-Unapproved (Get-Data xtapsync | Where-Object { $_.identitySynchronization.groupSyncInbound.isSyncAllowed }).tenantId }
