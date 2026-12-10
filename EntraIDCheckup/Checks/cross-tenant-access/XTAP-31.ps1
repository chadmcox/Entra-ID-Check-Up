<#PSScriptInfo
.VERSION 2026.12
.GUID 2dff49e4-f064-41e0-8838-210b053b5e62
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
Control personal Microsoft accounts.
url: https://learn.microsoft.com/entra/external-id/tenant-restrictions-v2
#>
<#
.SYNOPSIS
Control personal Microsoft accounts (XTAP-31)
.DESCRIPTION
Personal accounts are an easy way to move data out.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Policy.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\XTAP-31.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-31" @args; return }
$script:checks["XTAP-31"] = {
    # The Microsoft accounts entry inherits the default tenant restrictions when its own setting is empty.
    $msa = Get-Partner | Where-Object { $_.tenantId -eq "9188040d-6c67-4c5b-b112-36a304b66dad" } | Select-Object -First 1
    $source = if ($null -ne $msa.tenantRestrictions) { "partner entry" } else { "default" }
    $s = Get-Effective $msa "tenantRestrictions"
    $users = $s.usersAndGroups; $apps = $s.applications
    $detail = "source=$source; users=$($users.accessType) $($users.targets.target -join ','); apps=$($apps.accessType) $($apps.targets.target -join ',')"
    $note = "Enforcement not verified: needs Global Secure Access, a corporate proxy or a Windows policy."
    $allApps = $apps.targets.target -contains "AllApplications"
    if ($users.accessType -eq "blocked" -and $apps.accessType -eq "blocked" -and $allApps) { New-Result "Review" "Blocked for all apps. $detail. $note" }
    elseif ($apps.accessType -eq "allowed" -and -not $allApps -and $apps.targets) { New-Result "Review" "Blocked except the listed apps. $detail. $note" }
    elseif ($apps.accessType -eq "blocked") { New-Result "Fail" "Only the listed apps are blocked. $detail." }
    else { New-Result "Fail" "Not blocked. $detail." }
}
