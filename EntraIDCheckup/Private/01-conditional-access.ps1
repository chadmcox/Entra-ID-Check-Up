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
function Test-Guest { param($p) (Test-AllUsers $p) -or $p.conditions.users.includeGuestsOrExternalUsers -or ($p.conditions.users.includeUsers -contains "GuestsOrExternalUsers") }
# On a Fail, name report-only policies that would have matched, so the fix is to turn one on rather than build a new one.
function Get-ReportOnlyNote {
    param([scriptblock]$Match)
    $ro = @(Get-Data ca | Where-Object { $_.state -eq "enabledForReportingButNotEnforced" } | Where-Object $Match)
    if ($ro.Count) { " Exists but report-only: $(@($ro | ForEach-Object { "$($_.displayName) ($($_.id))" }) -join '; ')." }
}
function Test-Policy {
    param([scriptblock]$Match, [string]$Missing = "No enabled policy matches.")
    $found = @(Get-Policy | Where-Object $Match)
    if ($found.Count) { New-Result "Pass" "Matched $(Format-Item $found). Review exclusions." } else { New-Result "Fail" "$Missing$(Get-ReportOnlyNote $Match)" }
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
        -not ($found | Where-Object { (Test-AllUsers $_) -or $_.conditions.users.includeRoles -contains $role })
    } | ForEach-Object { $script:criticalRoles[$_] }
    if (@($uncovered).Count) { New-Result "Fail" "Roles not covered $(Format-Item @($uncovered)).$(Get-ReportOnlyNote $Match)" } else { New-Result "Pass" "All critical roles covered. Review exclusions." }
}
