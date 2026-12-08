# EID-038: Stale device objects are removed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-038" @args; return }
$script:checks["EID-038"] = { Test-None (Get-Data devices | Where-Object { Test-Old $_.approximateLastSignInDateTime 180 }) }
