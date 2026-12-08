# AGT-25: Agents that expose app roles require assignment
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-25" @args; return }
$script:checks["AGT-25"] = { Test-None (Get-Data bpprincipals | Where-Object { $_.appRoles -and -not $_.appRoleAssignmentRequired }) }
