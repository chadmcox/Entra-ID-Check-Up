<#PSScriptInfo
.VERSION 2026.12
.GUID 12913bb9-f4cc-44e4-8667-f1dd5c3214ba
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
Remove standing admin access.
url: https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-configure
#>
<#
.SYNOPSIS
Remove standing admin access (EID-063)
.DESCRIPTION
Permanent active assignments are usable by anyone who steals the session. Emergency accounts are ignored.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: RoleAssignmentSchedule.Read.Directory; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-063.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-063" @args; return }
$script:checks["EID-063"] = {
    $standing = @(Get-Data active | Where-Object { $_.assignmentType -eq "Assigned" -and -not $_.endDateTime -and $script:criticalRoles.Contains($_.roleDefinitionId) -and $_.principalId -notin $EmergencyAccountId })
    Test-None ($standing | ForEach-Object { "$($script:criticalRoles[$_.roleDefinitionId]): $($_.principal.displayName)" })
}
