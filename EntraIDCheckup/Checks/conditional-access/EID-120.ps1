<#PSScriptInfo
.VERSION 2026.12
.GUID 4aef956d-2191-473f-8e65-2b5d7ff56959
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
Remove any policy that blocks everyone.
url: https://learn.microsoft.com/entra/identity/conditional-access/plan-conditional-access
#>
<#
.SYNOPSIS
Remove any policy that blocks everyone (EID-120)
.DESCRIPTION
A policy blocking all users from all resources locks the tenant out.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Policy.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-120.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-120" @args; return }
$script:checks["EID-120"] = { Test-None (Get-Policy | Where-Object { (Test-AllUsers $_) -and (Test-AllApps $_) -and (Test-Grant $_ "block") -and (Test-NoRisk $_) -and -not $_.conditions.locations -and -not $_.conditions.authenticationFlows -and $_.conditions.clientAppTypes -contains "all" }) }
