# EID-203: Intune enrollment requires MFA every time
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-203" @args; return }
$script:checks["EID-203"] = { Test-Policy { (Test-AllUsers $_) -and (Test-Mfa $_) -and $_.conditions.applications.includeApplications -contains "d4ebce55-015a-49b5-a083-c84d1797ae8c" -and $_.sessionControls.signInFrequency.frequencyInterval -eq "everyTime" } }
