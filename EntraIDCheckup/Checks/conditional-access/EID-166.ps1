<#PSScriptInfo
.VERSION 2026.12
.GUID 6dbd1b34-efe6-438e-bd51-97e1b04e7755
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
Clean up deleted objects in Conditional Access.
url: https://learn.microsoft.com/entra/identity/conditional-access/concept-conditional-access-users-groups
#>
<#
.SYNOPSIS
Clean up deleted objects in Conditional Access (EID-166)
.DESCRIPTION
References to deleted users, groups or locations hide what a policy really covers.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Group.Read.All, Policy.Read.All, User.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-166.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-166" @args; return }
$script:checks["EID-166"] = {
    $known = @("All", "None", "GuestsOrExternalUsers", "AllTrusted") + @(Get-Data usersbasic).id + @(Get-Data groups).id + @(Get-Data locations).id
    $refs = Get-Data ca | ForEach-Object { $_.conditions.users.includeUsers; $_.conditions.users.excludeUsers; $_.conditions.users.includeGroups; $_.conditions.users.excludeGroups; $_.conditions.locations.includeLocations; $_.conditions.locations.excludeLocations }
    Test-None (@($refs) | Where-Object { $_ -match "^[0-9a-f-]{36}$" -and $_ -notin $known -and $_ -ne "00000000-0000-0000-0000-000000000000" } | Sort-Object -Unique)
}
