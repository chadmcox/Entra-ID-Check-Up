# EID-020: Legacy service principals are migrated or removed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-020" @args; return }
$script:checks["EID-020"] = { Test-None (Get-Data sps | Where-Object { $_.servicePrincipalType -eq "Legacy" }) }
