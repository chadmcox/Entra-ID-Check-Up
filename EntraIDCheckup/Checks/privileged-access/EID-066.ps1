# EID-066: Critical role activation requires approval
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-066" @args; return }
$script:checks["EID-066"] = { Test-None (Get-PimRule "Approval_EndUser_Assignment" @($script:globalAdmin, "e8611ab8-c189-46e8-94e1-60213ab1f814") | Where-Object { -not $_.rule.setting.isApprovalRequired }) }
