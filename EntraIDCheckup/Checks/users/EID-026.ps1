<#PSScriptInfo
.VERSION 2026.12
.GUID b327df86-e477-4e73-9571-48b00ee7667d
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
Disable cloud users who no longer sign in.
url: https://learn.microsoft.com/entra/identity/monitoring-health/howto-manage-inactive-user-accounts
#>
<#
.SYNOPSIS
Disable cloud users who no longer sign in (EID-026)
.DESCRIPTION
Dormant accounts keep their access and are rarely watched.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: AuditLog.Read.All, User.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-026.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-026" @args; return }
$script:checks["EID-026"] = { Test-None (Get-SignInUser | Where-Object { $_.accountEnabled -and $_.userType -eq "Member" -and -not $_.onPremisesSyncEnabled -and $_.id -notin $EmergencyAccountId -and (Test-Old $_.createdDateTime $StaleDays) -and (Test-Old $_.signInActivity.lastSuccessfulSignInDateTime $StaleDays) }) }
