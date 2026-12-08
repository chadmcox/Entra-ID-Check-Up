<#PSScriptInfo
.VERSION 2026.12
.GUID 266b9b87-f143-4883-b9d7-41ceddc2bcad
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
Investigate apps that keep failing to sign in.
url: https://learn.microsoft.com/entra/identity-platform/reference-error-codes
#>
<#
.SYNOPSIS
Investigate apps that keep failing to sign in (EID-049)
.DESCRIPTION
A high failure rate points to broken configuration or credential guessing. The report lists apps under 30 percent success over 30 days.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Reports.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-049.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-049" @args; return }
$script:checks["EID-049"] = { New-Result "Review" "Review the application sign-in failure report: $(@(Get-GraphItem 'reports/getAzureADApplicationSignInSummary(period=''D30'')' | Where-Object { $_.successPercentage -lt 30 -and $_.failedSignInCount -gt 4 } | ForEach-Object { $_.appDisplayName }) -join '; ')" }
