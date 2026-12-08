# EID-193: Active Entra recommendations are tracked
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-193" @args; return }
$script:checks["EID-193"] = { Test-None (Get-Data recommend | Where-Object { $_.status -eq "active" }) "Review" }
