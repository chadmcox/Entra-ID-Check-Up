# XTAP-05: Default B2B direct connect outbound is blocked
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-05" @args; return }
$script:checks["XTAP-05"] = { Test-Pass (Test-Blocked (Get-Xtap).b2bDirectConnectOutbound) "Default direct connect outbound." }
