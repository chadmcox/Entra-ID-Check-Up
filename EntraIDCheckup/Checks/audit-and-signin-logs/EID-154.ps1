# EID-154: Federation setting changes are verified
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-154" @args; return }
$script:checks["EID-154"] = { Test-None (Get-AuditSummary (Get-Audit "activityDisplayName eq 'Set federation settings on domain'" 30)) "Review" }
