# GAP-20: Global Administrator activation raises an alert and needs approval
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-20" @args; return }
$script:checks["GAP-20"] = { Test-Pass ([bool](Get-PimRule "Approval_EndUser_Assignment" @($script:globalAdmin)).rule.setting.isApprovalRequired) "Approval required for Global Administrator. Confirm the alert separately." }
