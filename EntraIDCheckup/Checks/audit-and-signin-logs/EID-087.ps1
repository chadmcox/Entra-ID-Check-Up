# EID-087: Recent user consents are reviewed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-087" @args; return }
$script:checks["EID-087"] = { Test-None (Get-AuditSummary (Get-Audit "activityDisplayName eq 'Consent to application'" 30)) "Review" }
