# EID-089: Microsoft first-party principals have no added credentials
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-089" @args; return }
$script:checks["EID-089"] = { Test-None (Get-Data sps | Where-Object { $_.appOwnerOrganizationId -in $script:microsoftTenants -and $_.passwordCredentials }) "Review" }
