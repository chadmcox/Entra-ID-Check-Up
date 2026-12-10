<#PSScriptInfo
.VERSION 2026.12
.GUID 407f317a-a021-4b3a-b42a-678942bbc4af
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
Exclude sync accounts from Temporary Access Pass.
url: https://learn.microsoft.com/entra/identity/authentication/howto-authentication-temporary-access-pass
#>
<#
.SYNOPSIS
Exclude sync accounts from Temporary Access Pass (EID-196)
.DESCRIPTION
A pass issued to a sync account is an easy way to take it over. This lists sync accounts the Temporary Access Pass policy reaches.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: GroupMember.Read.All, Organization.Read.All, Policy.Read.AuthenticationMethod, RoleEligibilitySchedule.Read.Directory, RoleManagement.Read.Directory, User.Read.All, User.ReadBasic.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-196.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-196" @args; return }
$script:checks["EID-196"] = {
    $tap = Get-Method "TemporaryAccessPass"
    if ($tap.state -ne "enabled") { return New-Result "Pass" "Temporary Access Pass is disabled." }
    if (-not (Test-Hybrid)) { return Skip-Cloud }
    $all = $tap.includeTargets.id -contains "all_users"
    $included = @($tap.includeTargets | Where-Object { $_.targetType -eq "group" -and $_.id -ne "all_users" } | ForEach-Object { Get-GroupUserId $_.id })
    $excluded = @($tap.excludeTargets | Where-Object { $_.targetType -eq "group" } | ForEach-Object { Get-GroupUserId $_.id })
    Test-None (Get-SyncUser | Where-Object { ($all -or $_.id -in $included) -and $_.id -notin $excluded })
}
