# EID-178: Privileged accounts with user risk are blocked
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-178" @args; return }
$script:checks["EID-178"] = { Test-RoleCoverage { (Test-AllApps $_) -and ((Test-Grant $_ "block") -or (Test-Grant $_ "passwordChange")) -and $_.conditions.userRiskLevels -contains "high" } }
