<#PSScriptInfo
.VERSION 2026.12
.GUID b494aa11-d3c7-42c5-a929-56dfdf069d7b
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
Match app policies to app assignments.
url: https://learn.microsoft.com/entra/identity/conditional-access/concept-conditional-access-cloud-apps
#>
<#
.SYNOPSIS
Match app policies to app assignments (EID-122)
.DESCRIPTION
If policy groups differ from app assignment groups, some users reach an app without its controls. This compares the two for group-scoped policies on apps that require assignment.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Policy.Read.All Application.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-122.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-122" @args; return }
$script:checks["EID-122"] = {
    # Group-scoped policies on apps that require assignment: every assigned group should also be in the policy.
    Test-None (Get-Policy | Where-Object { -not (Test-AllApps $_) -and -not (Test-AllUsers $_) -and $_.conditions.users.includeGroups } | ForEach-Object {
        $p = $_
        $p.conditions.applications.includeApplications | Where-Object { $_ -match "^[0-9a-f-]{36}$" } | ForEach-Object {
            $app = $_
            $sp = Get-Data sps | Where-Object { $_.appId -eq $app } | Select-Object -First 1
            if ($sp.appRoleAssignmentRequired) {
                $missing = @(Get-GraphItem "servicePrincipals/$($sp.id)/appRoleAssignedTo" | Where-Object { $_.principalType -eq "Group" -and $_.principalId -notin $p.conditions.users.includeGroups })
                if ($missing.Count) { "$($p.displayName): $($sp.displayName) has $($missing.Count) assigned groups the policy doesn't include" }
            }
        }
    }) "Review"
}
