<#PSScriptInfo
.VERSION 2026.12
.GUID 27974d9d-9dcf-49c6-a2e2-fc0920c0ae9a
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
Keep blueprint credentials short-lived.
url: https://learn.microsoft.com/entra/agent-id/agent-blueprint
#>
<#
.SYNOPSIS
Keep blueprint credentials short-lived (AGT-11)
.DESCRIPTION
This flags credentials expiring within 30 days or valid for more than a year.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: AgentIdentity.Read.All, AgentIdentityBlueprint.Read.All, AgentIdentityBlueprintPrincipal.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\AGT-11.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-11" @args; return }
$script:checks["AGT-11"] = { Test-None (Get-Blueprint | Where-Object { @($_.passwordCredentials) + @($_.keyCredentials) | Where-Object { $_ -and ([datetime]$_.endDateTime -lt (Get-Date).AddDays(30) -or ([datetime]$_.endDateTime - [datetime]$_.startDateTime).TotalDays -gt 366) } }) }
