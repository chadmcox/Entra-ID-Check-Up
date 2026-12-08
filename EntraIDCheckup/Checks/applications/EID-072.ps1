<#PSScriptInfo
.VERSION 2026.12
.GUID ba45bd3d-6c17-422e-a9ea-ebde96917b4a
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
Disable apps nobody uses.
url: https://learn.microsoft.com/entra/identity/monitoring-health/recommendation-remove-unused-apps
#>
<#
.SYNOPSIS
Disable apps nobody uses (EID-072)
.DESCRIPTION
Unused apps keep credentials and permissions that can be abused.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Application.Read.All, AuditLog.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Cloud: Global only; the API is not offered in USGov or USGovDoD.
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-072.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-072" @args; return }
$script:checks["EID-072"] = { $activity = @(Get-GraphItem "reports/servicePrincipalSignInActivities"); $recent = @($activity | Where-Object { -not (Test-Old $_.lastSignInActivity.lastSignInDateTime $StaleDays) }).appId; Test-None (Get-ThirdPartySp | Where-Object { $_.accountEnabled -and $_.appId -notin $recent }) "Review" }
