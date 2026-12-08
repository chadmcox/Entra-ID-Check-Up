# GAP-23: Authentication transfer is blocked
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-23" @args; return }
$script:checks["GAP-23"] = { Test-Policy { (Test-Grant $_ "block") -and $_.conditions.authenticationFlows.transferMethods -match "authenticationTransfer" } }
