<#PSScriptInfo
.VERSION 2026.12
.GUID f744170b-2153-46ec-bcc5-968655ee9827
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
Require approval to activate every critical role.
url: https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-how-to-change-default-settings
#>
<#
.SYNOPSIS
Require approval to activate every critical role (EID-066)
.DESCRIPTION
Approval stops one compromised account from silently activating top privilege.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: RoleManagementPolicy.Read.Directory; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-066.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-066" @args; return }
# Every critical role, from the Approval_EndUser_Assignment rule of that role's own policy. A missing rule counts as no approval.
$script:checks["EID-066"] = { Test-None (Get-PimRule "Approval_EndUser_Assignment" | Where-Object { -not $_.rule.setting.isApprovalRequired } | ForEach-Object { "$($_.displayName) (role $($_.roleDefinitionId), policy $($_.policyId))" }) }
