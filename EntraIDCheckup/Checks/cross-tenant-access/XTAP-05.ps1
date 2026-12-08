<#PSScriptInfo
.VERSION 2026.12
.GUID 4cc98a64-6100-42f3-a3f0-2b86d2ffc88d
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
Block outbound direct connect by default.
url: https://learn.microsoft.com/entra/external-id/cross-tenant-access-settings-b2b-direct-connect
#>
<#
.SYNOPSIS
Block outbound direct connect by default (XTAP-05)
.DESCRIPTION
Your users could otherwise join any organization's shared channels.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Policy.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\XTAP-05.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-05" @args; return }
$script:checks["XTAP-05"] = { Test-Pass (Test-Blocked (Get-Xtap).b2bDirectConnectOutbound) "Default direct connect outbound." }
