# EID-153: Domain authentication changes are verified
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-153" @args; return }
$script:checks["EID-153"] = { Test-None (@(Get-AuditSummary (Get-Audit "activityDisplayName eq 'Set domain authentication'" 30)) + @(Get-AuditSummary (Get-Audit "activityDisplayName eq 'Set DirSyncEnabled flag'" 30))) "Review" }
