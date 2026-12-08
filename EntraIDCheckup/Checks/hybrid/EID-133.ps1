# EID-133: Authentication authority is cloud-based
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-133" @args; return }
$script:checks["EID-133"] = { Test-None (Get-Data domains | Where-Object { $_.authenticationType -eq "Federated" }) "Review" }
