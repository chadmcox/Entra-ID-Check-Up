# EID-086: Recent tenant-wide consents are verified
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-086" @args; return }
$script:checks["EID-086"] = { Test-None (Get-AuditSummary (Get-Audit "activityDisplayName eq 'Consent to application'")) "Review" }
