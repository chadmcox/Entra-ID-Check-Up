<#PSScriptInfo
.VERSION 2026.12
.GUID e2e13b4b-9f62-40ad-930a-fd4a89956ba1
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
Conditional Access helper functions.
url: Microsoft Graph authentication commands - https://learn.microsoft.com/powershell/microsoftgraph/authentication-commands
#>
# Conditional Access helpers and checks. A matching policy does not prove every exclusion is safe.
$script:phishResistant = "00000000-0000-0000-0000-000000000004"
function Get-Policy { Get-Data ca | Where-Object { $_.state -eq "enabled" } }
function Test-AllUsers { param($p) $p.conditions.users.includeUsers -contains "All" }
function Test-AllApps { param($p) $p.conditions.applications.includeApplications -contains "All" }
function Test-Grant { param($p, $c) $p.grantControls.builtInControls -contains $c }
function Test-Mfa { param($p) (Test-Grant $p "mfa") -or $p.grantControls.authenticationStrength }
function Test-Strong { param($p) $p.grantControls.authenticationStrength.id -eq $script:phishResistant }
function Test-NoRisk { param($p) -not $p.conditions.signInRiskLevels -and -not $p.conditions.userRiskLevels }
function Test-NoLocationExclusion { param($p) -not $p.conditions.locations.excludeLocations }
# Guests count as covered only for the B2B collaboration types the policy includes and doesn't exclude.
# A type list limited to some external tenants is partial, and so is an exclusion limited to some tenants.
$script:guestTypes = "b2bCollaborationGuest", "b2bCollaborationMember"
function Get-GuestType {
    param($p)
    $u = $p.conditions.users
    $in = if ((Test-AllUsers $p) -or $u.includeUsers -contains "GuestsOrExternalUsers") { $script:guestTypes }
          elseif ($u.includeGuestsOrExternalUsers.externalTenants.membershipKind -ne "enumerated") { @($u.includeGuestsOrExternalUsers.guestOrExternalUserTypes -split "\s*,\s*") }
    $out = if ($u.excludeUsers -contains "GuestsOrExternalUsers") { $script:guestTypes } else { @($u.excludeGuestsOrExternalUsers.guestOrExternalUserTypes -split "\s*,\s*") }
    @($script:guestTypes | Where-Object { $_ -in $in -and $_ -notin $out })
}
function Test-GuestPartial {
    param($p)
    $u = $p.conditions.users
    $tenantScoped = $u.includeGuestsOrExternalUsers.externalTenants.membershipKind -eq "enumerated" -or $u.excludeGuestsOrExternalUsers.externalTenants.membershipKind -eq "enumerated"
    $tenantScoped -or @(Get-GuestType $p).Count -gt 0
}
function Test-Guest {
    param($p)
    $u = $p.conditions.users
    @(Get-GuestType $p).Count -eq $script:guestTypes.Count -and $u.excludeGuestsOrExternalUsers.externalTenants.membershipKind -ne "enumerated"
}
# On a Fail, name report-only policies that would have matched, so the fix is to turn one on rather than build a new one.
function Get-ReportOnlyNote {
    param([scriptblock]$Match, [scriptblock]$And = { $true })
    $ro = @(Get-Data ca | Where-Object { $_.state -eq "enabledForReportingButNotEnforced" } | Where-Object $Match | Where-Object $And)
    if ($ro.Count) { " Exists but report-only: $(@($ro | ForEach-Object { "$($_.displayName) ($($_.id))" }) -join '; ')." }
}
function Test-Policy {
    param([scriptblock]$Match, [string]$Missing = "No enabled policy matches.")
    $found = @(Get-Policy | Where-Object $Match)
    if ($found.Count) { New-Result "Pass" "Matched $(Format-Item $found). Review exclusions." } else { New-Result "Fail" "$Missing$(Get-ReportOnlyNote $Match)" }
}
# Like Test-Policy for policies that must cover guests: Pass on full guest coverage, Review when a policy covers only some guest types or tenants.
function Test-GuestPolicy {
    param([scriptblock]$Match)
    $found = @(Get-Policy | Where-Object $Match)
    $full = @($found | Where-Object { Test-Guest $_ })
    $partial = @($found | Where-Object { Test-GuestPartial $_ })
    if ($full.Count) { New-Result "Pass" "Matched $(Format-Item $full). Review exclusions." }
    elseif ($partial.Count) {
        $detail = $partial | ForEach-Object {
            $u = $_.conditions.users
            $tenants = if ("enumerated" -in $u.includeGuestsOrExternalUsers.externalTenants.membershipKind, $u.excludeGuestsOrExternalUsers.externalTenants.membershipKind) { "; limited to some external tenants" }
            "$($_.displayName) ($($_.id)): covers $(if (@(Get-GuestType $_).Count) { @(Get-GuestType $_) -join ', ' } else { 'no B2B collaboration types for every tenant' })$tenants"
        }
        New-Result "Review" "Covers only some guests. $($detail -join ' | '). Needs $($script:guestTypes -join ' and ')."
    }
    else { New-Result "Fail" "No enabled policy covers guests.$(Get-ReportOnlyNote $Match { Test-GuestPartial $_ })" }
}
function Get-ExclusionGroup {
    $ids = Get-Policy | ForEach-Object { $_.conditions.users.excludeGroups } | Sort-Object -Unique
    Get-Data groups | Where-Object { $_.id -in $ids }
}
function Test-RoleCoverage {
    param([scriptblock]$Match)
    $found = @(Get-Policy | Where-Object $Match)
    $uncovered = $script:criticalRoles.Keys | Where-Object {
        $role = $_
        # A role excluded from a policy isn't covered by it, even when the policy targets All users.
        -not ($found | Where-Object { ((Test-AllUsers $_) -or $_.conditions.users.includeRoles -contains $role) -and $_.conditions.users.excludeRoles -notcontains $role })
    } | ForEach-Object { $script:criticalRoles[$_] }
    if (@($uncovered).Count) { New-Result "Fail" "Roles not covered $(Format-Item @($uncovered)).$(Get-ReportOnlyNote $Match)" } else { New-Result "Pass" "All critical roles covered. Review exclusions." }
}
