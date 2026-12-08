# EID-061: Privileged role activation has at least two approvers
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-061" @args; return }
$script:checks["EID-061"] = { Test-None (Get-PimRule "Approval_EndUser_Assignment" | Where-Object { $_.rule.setting.isApprovalRequired -and @($_.rule.setting.approvalStages.primaryApprovers).Count -lt 2 }) "Review" }
