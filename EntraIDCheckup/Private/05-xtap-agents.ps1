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
