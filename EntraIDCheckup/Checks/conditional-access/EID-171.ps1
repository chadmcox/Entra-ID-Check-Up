# EID-171: Risky sign-ins by privileged accounts are blocked
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-171" @args; return }
$script:checks["EID-171"] = { Test-RoleCoverage { (Test-AllApps $_) -and (Test-Grant $_ "block") -and $_.conditions.signInRiskLevels -contains "high" -and $_.conditions.signInRiskLevels -contains "medium" -and $_.conditions.signInRiskLevels -contains "low" } }
