# XTAP-19: Inbound user synchronization is allowed only from intended source tenants
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-19" @args; return }
$script:checks["XTAP-19"] = { Test-Unapproved (Get-Data xtapsync | Where-Object { $_.identitySynchronization.userSyncInbound.isSyncAllowed }).tenantId }
