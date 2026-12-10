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
# Tenant restrictions v2. Blocking only listed apps leaves every other app open (Fail). Blocking all apps, or allowing only listed apps,
# is Review, because the setting does nothing until Global Secure Access, a corporate proxy or a Windows policy sends the header.
function Test-TenantRestriction {
    param($Setting, [string]$Source)
    $users = $Setting.usersAndGroups; $apps = $Setting.applications
    $detail = "source=$Source; users=$($users.accessType) $($users.targets.target -join ','); apps=$($apps.accessType) $($apps.targets.target -join ',')"
    $note = "Enforcement not verified: needs Global Secure Access, a corporate proxy or a Windows policy."
    $allApps = $apps.targets.target -contains "AllApplications"
    if ($users.accessType -eq "blocked" -and $apps.accessType -eq "blocked" -and $allApps) { New-Result "Review" "Blocked for all apps. $detail. $note" }
    elseif ($apps.accessType -eq "allowed" -and -not $allApps -and $apps.targets) { New-Result "Review" "Blocked except the listed apps. $detail. $note" }
    elseif ($apps.accessType -eq "blocked") { New-Result "Fail" "Only the listed apps are blocked. $detail." }
    else { New-Result "Fail" "Not blocked. $detail." }
}
function Test-Unapproved {
    param([object[]]$TenantId)
    $other = @($TenantId | Where-Object { $_ -and $_ -notin $ApprovedPartnerTenantId })
    Test-None $other $(if ($ApprovedPartnerTenantId.Count) { "Fail" } else { "Review" })
}
function Get-Blueprint { Get-Data blueprints }
function Get-AgentObject { @(Get-Data agents) + @(Get-Data bpprincipals) }
function Get-Relation { param($Blueprint, $Name) Get-GraphItem "applications/$($Blueprint.id)/microsoft.graph.agentIdentityBlueprint/$Name" }
function Get-AgentIdList { @(Get-Data agents).id + @(Get-Data bpprincipals).id + @(Get-Data agentusers).id }
