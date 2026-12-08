# EID-160: Guest sessions have a sign-in frequency
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-160" @args; return }
$script:checks["EID-160"] = { Test-Policy { (Test-Guest $_) -and (Test-AllApps $_) -and $_.sessionControls.signInFrequency.isEnabled } }
