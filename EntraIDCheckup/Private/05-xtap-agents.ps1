<#PSScriptInfo
.VERSION 2026.12
.GUID 02a5cf11-8869-4608-94ac-58438497c0ac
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
Cross-tenant access and agent identity helper functions.
url: Microsoft Graph authentication commands - https://learn.microsoft.com/powershell/microsoftgraph/authentication-commands
#>
# Cross-tenant access (XTAP) and agent identity checks.
function Get-Xtap { Get-Data xtapdefault | Select-Object -First 1 }
function Get-Partner { Get-Data xtappartners }
function Get-Effective { param($Partner, $Name) if ($null -ne $Partner.$Name) { $Partner.$Name } else { (Get-Xtap).$Name } }
function Test-Blocked { param($Setting) $Setting.usersAndGroups.accessType -eq "blocked" -and $Setting.applications.accessType -eq "blocked" }
function Test-Unapproved {
    param([object[]]$TenantId)
    $other = @($TenantId | Where-Object { $_ -and $_ -notin $ApprovedPartnerTenantId })
    Test-None $other $(if ($ApprovedPartnerTenantId.Count) { "Fail" } else { "Review" })
}
function Get-Blueprint { Get-Data blueprints }
function Get-AgentObject { @(Get-Data agents) + @(Get-Data bpprincipals) }
function Get-Relation { param($Blueprint, $Name) Get-GraphItem "applications/$($Blueprint.id)/microsoft.graph.agentIdentityBlueprint/$Name" }
function Get-AgentIdList { @(Get-Data agents).id + @(Get-Data bpprincipals).id + @(Get-Data agentusers).id }
