# EID-094: Dynamic group processing is active
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-094" @args; return }
$script:checks["EID-094"] = { Test-None (Get-Data groups | Where-Object { $_.membershipRuleProcessingState -eq "Paused" }) }
