# EID-211: Role-granting rights are limited
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-211" @args; return }
$script:checks["EID-211"] = { Test-None (Get-SpName (Get-GraphAppRole "^(AppRoleAssignment\.ReadWrite\.All|RoleManagement\.ReadWrite\.Directory)$").principalId) "Review" }
