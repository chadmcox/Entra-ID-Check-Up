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
function Test-Policy {
    param([scriptblock]$Match, [string]$Missing = "No enabled policy matches.")
    $found = @(Get-Policy | Where-Object $Match)
    if ($found.Count) { New-Result "Pass" "Matched $(Format-Item $found). Review exclusions." } else { New-Result "Fail" $Missing }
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
    if (@($uncovered).Count) { New-Result "Fail" "Roles not covered $(Format-Item @($uncovered))" } else { New-Result "Pass" "All critical roles covered. Review exclusions." }
}
