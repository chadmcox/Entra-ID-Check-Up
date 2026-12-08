# EID-006: User consent to applications is restricted
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-006" @args; return }
$script:checks["EID-006"] = { Test-Pass ((Get-DefaultPermission).permissionGrantPoliciesAssigned -notcontains "ManagePermissionGrantsForSelf.microsoft-user-default-legacy" -and (Get-Data authz).permissionGrantPolicyIdsAssignedToDefaultUserRole -notcontains "ManagePermissionGrantsForSelf.microsoft-user-default-legacy") "Legacy consent policy must not be assigned to default users." }
