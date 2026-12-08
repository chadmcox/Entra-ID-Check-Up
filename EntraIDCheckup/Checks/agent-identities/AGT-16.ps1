# AGT-16: Grants on blueprint principals are reviewed as grants to all child agents
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-16" @args; return }
$script:checks["AGT-16"] = { Test-None (Get-Data bpprincipals | Where-Object { (Get-GraphItem "servicePrincipals/$($_.id)/appRoleAssignments") -or (Get-GraphItem "servicePrincipals/$($_.id)/oauth2PermissionGrants") }) "Review" }
