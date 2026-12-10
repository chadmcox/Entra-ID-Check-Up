<#PSScriptInfo
.VERSION 2026.12
.GUID a27bd19a-d1f9-4328-9db2-cf7e425043f7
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
Keep Teams and Skype off admin accounts.
url: https://learn.microsoft.com/entra/identity/role-based-access-control/security-planning
#>
<#
.SYNOPSIS
Keep Teams and Skype off admin accounts (EID-078)
.DESCRIPTION
Chat on an admin account is a phishing path. Admin accounts should be separate from everyday ones. This lists admins with an IM address or an enabled Teams or Skype plan.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: GroupMember.Read.All RoleEligibilitySchedule.Read.Directory RoleManagement.Read.Directory User.Read.All User.ReadBasic.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-078.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-078" @args; return }
$script:checks["EID-078"] = { Test-None (Get-RoleUser | Where-Object { $_.imAddresses -or ($_.assignedPlans | Where-Object { $_.capabilityStatus -eq "Enabled" -and $_.service -in "TeamspaceAPI", "MicrosoftCommunicationsOnline" }) }) "Review" }
