# EID-123: Sign-in frequency for all users is intentional
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-123" @args; return }
$script:checks["EID-123"] = { Test-None (Get-Policy | Where-Object { (Test-AllUsers $_) -and $_.sessionControls.signInFrequency.isEnabled -and (Test-NoRisk $_) }) "Review" }
