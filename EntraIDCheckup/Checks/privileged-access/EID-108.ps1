# EID-108: Privileged accounts have no everyday application assignments
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-108" @args; return }
$script:checks["EID-108"] = { Test-None (Get-RoleUser | Where-Object { Get-GraphItem "users/$($_.id)/appRoleAssignments" }) "Review" }
