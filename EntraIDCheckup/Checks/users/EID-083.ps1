<#PSScriptInfo
.VERSION 2026.12
.GUID 4dd27fc5-e679-425a-82d8-33352b29bc50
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
Test and monitor emergency accounts.
url: https://learn.microsoft.com/entra/identity/role-based-access-control/security-emergency-access
#>
<#
.SYNOPSIS
Test and monitor emergency accounts (EID-083)
.DESCRIPTION
An untested emergency account may not work when needed, and an unmonitored one can be abused. Needs -EmergencyAccountId.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: AuditLog.Read.All, User.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-083.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-083" @args; return }
$script:checks["EID-083"] = {
    if (-not $EmergencyAccountId.Count) { return New-Result "Skipped" "Provide -EmergencyAccountId." }
    New-Result "Review" "Confirm drill and alert records. Last sign-ins: $((Get-Data users | Where-Object { $_.id -in $EmergencyAccountId } | ForEach-Object { "$($_.userPrincipalName)=$($_.signInActivity.lastSignInDateTime)" }) -join '; ')"
}
