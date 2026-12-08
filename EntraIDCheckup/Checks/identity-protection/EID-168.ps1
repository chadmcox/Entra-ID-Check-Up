# EID-168: Stale risky users are resolved
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-168" @args; return }
$script:checks["EID-168"] = { Test-None (Get-Data riskyusers | Where-Object { Test-Old $_.riskLastUpdatedDateTime 30 }) }
