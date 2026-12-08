# EID-181: High user risk requires remediation or block
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-181" @args; return }
$script:checks["EID-181"] = { Test-Policy { (Test-AllUsers $_) -and (Test-AllApps $_) -and $_.conditions.userRiskLevels -contains "high" -and ((Test-Grant $_ "block") -or (Test-Grant $_ "passwordChange") -or (Test-Grant $_ "riskRemediation")) } }
