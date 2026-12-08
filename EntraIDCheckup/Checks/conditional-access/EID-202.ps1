# EID-202: Device code flow is blocked
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-202" @args; return }
$script:checks["EID-202"] = { Test-Policy { (Test-AllUsers $_) -and (Test-Grant $_ "block") -and $_.conditions.authenticationFlows.transferMethods -match "deviceCodeFlow" } }
