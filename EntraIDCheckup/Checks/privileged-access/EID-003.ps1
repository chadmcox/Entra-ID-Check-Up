<#PSScriptInfo
.VERSION 2026.12
.GUID d54a2e4c-85d9-414b-8b65-aa37eda6aef5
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
Get every admin registered for MFA.
url: https://learn.microsoft.com/entra/identity/role-based-access-control/security-planning
#>
<#
.SYNOPSIS
Get every admin registered for MFA (EID-003)
.DESCRIPTION
An admin with no MFA method can be taken over with a password alone. This lists users in any directory role, active or eligible, with no MFA method.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: AuditLog.Read.All GroupMember.Read.All RoleEligibilitySchedule.Read.Directory RoleManagement.Read.Directory User.Read.All User.ReadBasic.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-003.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-003" @args; return }
$script:checks["EID-003"] = { $roles = @(@(Get-Data assignments).roleDefinitionId + @(Get-Data eligible).roleDefinitionId | Sort-Object -Unique); Test-None (Get-Registration (Get-RoleUser $roles).id | Where-Object { -not $_.isMfaRegistered }) }
