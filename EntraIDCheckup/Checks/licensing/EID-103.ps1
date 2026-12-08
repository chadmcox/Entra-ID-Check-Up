<#PSScriptInfo
.VERSION 2026.12
.GUID 7e8984c4-2706-4dd7-bdf9-e92f502ad592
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
Check your licenses cover the features you use.
url: https://learn.microsoft.com/entra/fundamentals/licensing
#>
<#
.SYNOPSIS
Check your licenses cover the features you use (EID-103)
.DESCRIPTION
Some controls here need Entra ID P1, P2 or Governance licenses. This is information, not a failure.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: LicenseAssignment.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-103.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-103" @args; return }
$script:checks["EID-103"] = { New-Result "Review" "Entra ID P1: $(Test-License 'AAD_PREMIUM'); P2: $(Test-License 'AAD_PREMIUM_P2'); Governance: $(Test-License 'Entra_Identity_Governance'). Compare with the features you use." }
