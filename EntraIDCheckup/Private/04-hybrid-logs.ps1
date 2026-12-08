# Hybrid, risk and log checks. Log checks are limited to your tenant's retention.
function Get-Since { param([int]$Days) (Get-Date).ToUniversalTime().AddDays(-$Days).ToString("yyyy-MM-ddTHH:mm:ssZ") }
function Get-SignIn { param([string]$Filter, [int]$Days = 3) Get-GraphItem "auditLogs/signIns?`$filter=$([uri]::EscapeDataString("createdDateTime ge $(Get-Since $Days) and $Filter"))&`$top=999" }
function Get-Audit { param([string]$Filter, [int]$Days = 7) Get-GraphItem "auditLogs/directoryAudits?`$filter=$([uri]::EscapeDataString("activityDateTime ge $(Get-Since $Days) and $Filter"))" }
function Get-AuditSummary { param($Event) $Event | ForEach-Object { "$($_.activityDisplayName) by $($_.initiatedBy.user.userPrincipalName)$($_.initiatedBy.app.displayName)" } }
function Test-Hybrid { [bool](Get-Data org).onPremisesSyncEnabled }
function Skip-Cloud { New-Result "Skipped" "Tenant does not synchronize from on-premises." }
function Get-SyncUser { Get-RoleUser "d29b2b05-8046-44ba-8758-1e26182fcf32" }
