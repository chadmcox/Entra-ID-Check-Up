<#PSScriptInfo
.VERSION 2026.12
.GUID ad61a8b7-7ba7-4c70-b36d-744cc29f836d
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
Keep exclusion groups small.
url: https://learn.microsoft.com/entra/identity/conditional-access/concept-conditional-access-users-groups
#>
<#
.SYNOPSIS
Keep exclusion groups small (EID-213)
.DESCRIPTION
A large exclusion group leaves many users unprotected. This flags groups over 10 percent of members.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Group.Read.All, GroupMember.Read.All, Policy.Read.All, User.Read.All, User.ReadBasic.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-213.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-213" @args; return }
$script:checks["EID-213"] = {
    $total = @(Get-Data usersbasic | Where-Object { $_.accountEnabled -and $_.userType -eq "Member" }).Count
    Test-None (Get-ExclusionGroup | Where-Object { @(Get-GraphItem "groups/$($_.id)/transitiveMembers/microsoft.graph.user?`$select=id").Count -gt ($total * 0.1) }) "Review"
}
