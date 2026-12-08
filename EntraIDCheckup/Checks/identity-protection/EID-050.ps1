# EID-050: Open risk detections are triaged
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-050" @args; return }
$script:checks["EID-050"] = { Test-None (Get-Data detections | Where-Object { $_.riskEventType -ne "leakedCredentials" }) }
