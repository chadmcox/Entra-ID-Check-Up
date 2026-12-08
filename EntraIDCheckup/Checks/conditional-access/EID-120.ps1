# EID-120: No policy blocks all users from all resources
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-120" @args; return }
$script:checks["EID-120"] = { Test-None (Get-Policy | Where-Object { (Test-AllUsers $_) -and (Test-AllApps $_) -and (Test-Grant $_ "block") -and (Test-NoRisk $_) -and -not $_.conditions.locations -and -not $_.conditions.authenticationFlows -and $_.conditions.clientAppTypes -contains "all" }) }
