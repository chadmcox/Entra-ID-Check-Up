<#PSScriptInfo
.VERSION 2026.12
.GUID be606c49-71a7-47ca-b930-db21d0331ffd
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
Hybrid identity and log helper functions.
url: Microsoft Graph authentication commands - https://learn.microsoft.com/powershell/microsoftgraph/authentication-commands
#>
# Hybrid, risk and log checks. Log checks are limited to your tenant's retention.
function Get-Since { param([int]$Days) (Get-Date).ToUniversalTime().AddDays(-$Days).ToString("yyyy-MM-ddTHH:mm:ssZ") }
function Get-SignIn { param([string]$Filter, [int]$Days = 3) Get-GraphItem "auditLogs/signIns?`$filter=$([uri]::EscapeDataString("createdDateTime ge $(Get-Since $Days) and $Filter"))&`$top=999" }
function Get-Audit { param([string]$Filter, [int]$Days = 7) Get-GraphItem "auditLogs/directoryAudits?`$filter=$([uri]::EscapeDataString("activityDateTime ge $(Get-Since $Days) and $Filter"))" }
function Get-AuditSummary { param($Event) $Event | ForEach-Object { "$($_.activityDisplayName) by $($_.initiatedBy.user.userPrincipalName)$($_.initiatedBy.app.displayName)" } }
function Test-Hybrid { [bool](Get-Data org).onPremisesSyncEnabled }
function Skip-Cloud { New-Result "Skipped" "Tenant does not synchronize from on-premises." }
function Get-SyncUser { Get-RoleUser "d29b2b05-8046-44ba-8758-1e26182fcf32" }
