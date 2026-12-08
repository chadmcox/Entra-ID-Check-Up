# XTAP-01: Cross-tenant access defaults are deliberately set and recorded
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-01" @args; return }
$script:checks["XTAP-01"] = { New-Result $(if ((Get-Xtap).isServiceDefault) { "Review" } else { "Pass" }) "isServiceDefault=$((Get-Xtap).isServiceDefault)" }
