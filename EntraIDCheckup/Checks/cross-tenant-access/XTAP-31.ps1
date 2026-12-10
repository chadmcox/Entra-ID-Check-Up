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
    $msa = Get-Partner | Where-Object { $_.tenantId -eq "9188040d-6c67-4c5b-b112-36a304b66dad" } | Select-Object -First 1
    $source = if ($null -ne $msa.tenantRestrictions) { "partner entry" } else { "default" }
    $s = if ($null -ne $msa.tenantRestrictions) { $msa.tenantRestrictions } else { (Get-Xtap).tenantRestrictions }
    $detail = "source=$source; users=$($s.usersAndGroups.accessType) $($s.usersAndGroups.targets.target -join ','); apps=$($s.applications.accessType) $($s.applications.targets.target -join ',')"
    if (Test-Blocked $s) { New-Result "Review" "Configured. $detail. Enforcement not verified: needs Global Secure Access, a corporate proxy or a Windows policy." }
    else { New-Result "Fail" "Not blocked. $detail." }
}
