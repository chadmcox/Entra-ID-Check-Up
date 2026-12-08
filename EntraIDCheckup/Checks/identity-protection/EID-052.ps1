# EID-052: Users with leaked credentials are remediated
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-052" @args; return }
$script:checks["EID-052"] = { Test-None (Get-Data detections | Where-Object { $_.riskEventType -eq "leakedCredentials" }) }
