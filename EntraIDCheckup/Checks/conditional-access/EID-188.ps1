# EID-188: Unmanaged devices get short non-persistent sessions
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-188" @args; return }
$script:checks["EID-188"] = { Test-Policy { (Test-AllUsers $_) -and $_.conditions.devices.deviceFilter -and $_.sessionControls.signInFrequency.isEnabled -and $_.sessionControls.persistentBrowser.mode -eq "never" } }
