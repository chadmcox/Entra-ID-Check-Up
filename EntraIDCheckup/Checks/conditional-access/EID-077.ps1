# EID-077: Legacy authentication is blocked for all users
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-077" @args; return }
$script:checks["EID-077"] = { Test-Policy { (Test-AllUsers $_) -and (Test-AllApps $_) -and (Test-Grant $_ "block") -and $_.conditions.clientAppTypes -contains "other" -and $_.conditions.clientAppTypes -contains "exchangeActiveSync" } }
