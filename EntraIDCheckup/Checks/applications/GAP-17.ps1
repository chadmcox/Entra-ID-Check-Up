# GAP-17: No application has a permission path to Global Administrator
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-17" @args; return }
$script:checks["GAP-17"] = { Test-None (Get-SpName (Get-GraphAppRole "^(AppRoleAssignment\.ReadWrite\.All|RoleManagement\.ReadWrite\.Directory|Application\.ReadWrite\.All)$").principalId) "Review" }
