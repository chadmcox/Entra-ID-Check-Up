# XTAP-04: Default B2B direct connect inbound is blocked
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-04" @args; return }
$script:checks["XTAP-04"] = { Test-Pass (Test-Blocked (Get-Xtap).b2bDirectConnectInbound) "Default direct connect inbound." }
