<#PSScriptInfo
.VERSION 2026.12
.GUID e732ba7a-3d18-4f28-a3e9-6389342c2d3e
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
Block high-risk agents and clear the risk.
url: https://learn.microsoft.com/entra/identity/conditional-access/agent-id
#>
<#
.SYNOPSIS
Block high-risk agents and clear the risk (AGT-31)
.DESCRIPTION
A risky agent should lose access until investigated.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Policy.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\AGT-31.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-31" @args; return }
# CISA SCuBA MS.AAD.9.1v1 targets All resources. A block on only some apps leaves high-risk agents working everywhere else, so it doesn't count.
$script:checks["AGT-31"] = { Test-Policy { $_.conditions.agentIdRiskLevels -match "high" -and (Test-Grant $_ "block") -and (Test-AllApps $_) } "No enabled policy blocks high-risk agents on all resources. Verify in the portal." }
