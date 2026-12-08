# AGT-23: Foreign blueprint principals are on an approved list
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-23" @args; return }
$script:checks["AGT-23"] = { Test-None (Get-Data bpprincipals | Where-Object { $_.appOwnerOrganizationId -and $_.appOwnerOrganizationId -ne $tenant }) "Review" }
