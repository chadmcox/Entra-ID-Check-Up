# EID-185: Conditional Access exclusions are justified
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-185" @args; return }
$script:checks["EID-185"] = { Test-None (Get-Policy | Where-Object { $_.conditions.users.excludeUsers -or $_.conditions.users.excludeGroups -or $_.conditions.users.excludeRoles }) "Review" }
