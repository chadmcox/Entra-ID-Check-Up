# GAP-19: Fine-grained roles are used instead of Global Administrator
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-19" @args; return }
$script:checks["GAP-19"] = { $ga = @(Get-RoleUser $script:globalAdmin).Count; $all = @(Get-RoleUser).Count; New-Result "Review" "$ga of $all critical-role users are Global Administrators." }
