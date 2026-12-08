<#PSScriptInfo
.VERSION 2026.12
.GUID ef66f4f4-e2e9-4d53-a1ac-b452a5affc1f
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
Protect synced users with no MFA and old passwords.
url: https://learn.microsoft.com/entra/identity/authentication/how-to-mfa-registration-campaign
#>
<#
.SYNOPSIS
Protect synced users with no MFA and old passwords (EID-170)
.DESCRIPTION
Old passwords without MFA are easy to take over.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: AuditLog.Read.All, Organization.Read.All, User.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-170.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-170" @args; return }
$script:checks["EID-170"] = { if (-not (Test-Hybrid)) { return Skip-Cloud }; $no = @(Get-Data registration | Where-Object { -not $_.isMfaRegistered }).id; Test-None (Get-MemberUser | Where-Object { $_.accountEnabled -and $_.onPremisesSyncEnabled -and $_.id -in $no -and (Test-Old $_.lastPasswordChangeDateTime 365) }) }
