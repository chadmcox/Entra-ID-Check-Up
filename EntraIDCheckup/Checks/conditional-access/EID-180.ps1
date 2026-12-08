# EID-180: High and medium sign-in risk requires strong reauthentication
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-180" @args; return }
$script:checks["EID-180"] = { Test-Policy { (Test-AllUsers $_) -and (Test-AllApps $_) -and $_.conditions.signInRiskLevels -contains "high" -and $_.conditions.signInRiskLevels -contains "medium" -and ((Test-Grant $_ "block") -or ((Test-Mfa $_) -and $_.sessionControls.signInFrequency.frequencyInterval -eq "everyTime")) } }
