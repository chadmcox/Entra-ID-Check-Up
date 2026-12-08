<#PSScriptInfo
.VERSION 2026.12
.GUID a8b5813a-d4aa-45d4-bbd2-ac6119b4ea29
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
Move sync off password-based accounts.
url: https://learn.microsoft.com/entra/identity/hybrid/connect/authenticate-application-id
#>
<#
.SYNOPSIS
Move sync off password-based accounts (EID-167)
.DESCRIPTION
The listed sync account passwords are over a year old.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: GroupMember.Read.All, Organization.Read.All, RoleEligibilitySchedule.Read.Directory, RoleManagement.Read.Directory, User.Read.All, User.ReadBasic.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-167.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-167" @args; return }
$script:checks["EID-167"] = { if (-not (Test-Hybrid)) { return Skip-Cloud }; Test-None (Get-SyncUser | Where-Object { Test-Old $_.lastPasswordChangeDateTime 365 }) }
