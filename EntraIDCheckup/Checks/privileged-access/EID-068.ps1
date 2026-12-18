<#PSScriptInfo
.VERSION 2026.12
.GUID 7e5b45ae-85a5-4b9e-914e-ab01972e1362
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
Keep role activations short.
url: https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-how-to-change-default-settings
#>
<#
.SYNOPSIS
Keep role activations short (EID-068)
.DESCRIPTION
Long activations behave like standing access. This flags critical roles that allow more than 2 hours and other admin roles that allow more than 6 hours. PIM allows 1 to 24 hours and the two limits are recommendations of this module.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: RoleManagementPolicy.Read.Directory RoleManagement.Read.Directory; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-068.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-068" @args; return }
# Maximum activation (Expiration_EndUser_Assignment of each role's own policy): critical roles 2 hours, every other directory role 6 hours.
# Only a duration above the limit fails. A missing or unreadable duration is reported, never passed.
$script:checks["EID-068"] = {
    $name = @{}
    try { Get-Data roledefs | ForEach-Object { $name[$_.id] = $_.displayName } } catch { }
    # Critical roles first, so they show in the evidence even when every role is over the limit.
    Test-None (Get-Data pim | Sort-Object { -not $script:criticalRoles.Contains($_.roleDefinitionId) } | ForEach-Object {
        $role = $_.roleDefinitionId
        $limit = if ($script:criticalRoles.Contains($role)) { 2 } else { 6 }
        $max = ($_.policy.rules | Where-Object { $_.id -eq "Expiration_EndUser_Assignment" }).maximumDuration
        $hours = try { [System.Xml.XmlConvert]::ToTimeSpan($max).TotalHours } catch { $null }
        $label = "$(if ($name[$role]) { $name[$role] } else { $script:criticalRoles[$role] }) (role $role, policy $($_.policyId))"
        if ($null -eq $hours) { "$label`: duration '$max' missing or unreadable, limit ${limit}h" }
        elseif ($hours -gt $limit) { "$label`: $max is ${hours}h, limit ${limit}h" }
    })
}
