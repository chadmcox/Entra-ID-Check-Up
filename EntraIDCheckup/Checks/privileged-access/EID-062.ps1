<#PSScriptInfo
.VERSION 2026.12
.GUID a0ecf698-30cd-4875-8d4d-198d1196903e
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
Limit how many people are eligible for each role.
url: https://learn.microsoft.com/entra/identity/role-based-access-control/best-practices
#>
<#
.SYNOPSIS
Limit how many people are eligible for each role (EID-062)
.DESCRIPTION
Eligibility is access waiting to be activated. This flags any role with more than 10 eligible principals. The 10 is a threshold chosen by this module and not a Microsoft limit.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: RoleEligibilitySchedule.Read.Directory RoleManagement.Read.Directory; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-062.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-062" @args; return }
$script:checks["EID-062"] = { $name = Get-RoleName; Test-None (Get-Data eligible | Group-Object roleDefinitionId | Where-Object { $_.Count -gt 10 } | ForEach-Object { "$(if ($name[$_.Name]) { $name[$_.Name] } else { $_.Name })=$($_.Count)" }) "Review" }
