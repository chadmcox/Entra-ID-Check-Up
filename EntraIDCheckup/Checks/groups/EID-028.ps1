<#PSScriptInfo
.VERSION 2026.12
.GUID 05600bd9-8595-43a3-8026-05bda5eb6799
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
Review empty cloud security groups.
url: https://learn.microsoft.com/entra/identity/users/groups-self-service-management
#>
<#
.SYNOPSIS
Review empty cloud security groups (EID-028)
.DESCRIPTION
Empty groups clutter reviews and can later gain members who inherit forgotten access.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Group.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-028.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-028" @args; return }
$script:checks["EID-028"] = {
    $empty = @(Get-Data groupmembers | Where-Object { -not $_.members }).id
    $caGroup = @(Get-Policy | ForEach-Object { $_.conditions.users.includeGroups; $_.conditions.users.excludeGroups })
    # Empty is not proof of unused: Conditional Access, role-assignable and licence groups are kept. App role, access package, PIM and Copilot use are not checked.
    Test-None (Get-Data groups | Where-Object { $_.id -in $empty -and $_.securityEnabled -and -not $_.onPremisesSyncEnabled -and $_.groupTypes -notcontains "Unified" -and -not $_.isAssignableToRole -and -not @($_.assignedLicenses).Count -and $_.id -notin $caGroup }) "Review"
}
