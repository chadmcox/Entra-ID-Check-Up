# GAP-14: Report-only and Microsoft-managed policies have a decision date
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-14" @args; return }
$script:checks["GAP-14"] = { Test-None (Get-Data ca | Where-Object { $_.state -eq "enabledForReportingButNotEnforced" }) "Review" }
