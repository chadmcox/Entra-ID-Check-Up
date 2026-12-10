<#PSScriptInfo
.VERSION 2026.12
.GUID 64f96e59-72d6-4f74-baf7-6d2492c5baec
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
Give every blocking policy an exclusion.
url: https://learn.microsoft.com/entra/identity/role-based-access-control/security-emergency-access
#>
<#
.SYNOPSIS
Give every blocking policy an exclusion (EID-119)
.DESCRIPTION
A block policy with no exclusion can lock out every admin after a mistake or outage.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Policy.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-119.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-119" @args; return }
$script:checks["EID-119"] = { Test-None (Get-Policy | Where-Object { (Test-Grant $_ "block") -and $_.conditions.users.includeUsers -notcontains "None" -and -not ($_.conditions.users.excludeUsers -or $_.conditions.users.excludeGroups -or $_.conditions.users.excludeRoles) }) }
