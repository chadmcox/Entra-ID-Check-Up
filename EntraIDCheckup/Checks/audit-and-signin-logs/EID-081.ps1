# EID-081: Role membership changes are reviewed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-081" @args; return }
$script:checks["EID-081"] = { Test-None (Get-AuditSummary (Get-Audit "category eq 'RoleManagement'")) "Review" }
