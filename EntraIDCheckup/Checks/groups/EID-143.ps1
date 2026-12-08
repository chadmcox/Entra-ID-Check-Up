# EID-143: Security group names are unique
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-143" @args; return }
$script:checks["EID-143"] = { Test-None (Get-Data groups | Where-Object { $_.securityEnabled } | Group-Object displayName | Where-Object { $_.Count -gt 1 } | ForEach-Object { $_.Name }) "Review" }
