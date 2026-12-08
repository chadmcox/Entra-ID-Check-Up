# EID-110: Named locations contain only public IP ranges
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-110" @args; return }
$script:checks["EID-110"] = { Test-None (Get-Data locations | Where-Object { $_.ipRanges.cidrAddress -match "^(10\.|127\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)" }) }
