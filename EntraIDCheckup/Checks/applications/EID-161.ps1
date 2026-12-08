# EID-161: Residual Azure AD Graph permissions are removed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-161" @args; return }
$script:checks["EID-161"] = { Test-None (Get-Data apps | Where-Object { $_.requiredResourceAccess.resourceAppId -contains "00000002-0000-0000-c000-000000000000" }) }
