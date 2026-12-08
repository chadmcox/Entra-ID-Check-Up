# EID-102: Hybrid health monitoring is in place
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-102" @args; return }
$script:checks["EID-102"] = { New-Result "Review" "Entra ID P1 present: $(Test-License 'AAD_PREMIUM'). Confirm Connect Health or Cloud Sync monitoring." }
