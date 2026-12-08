# XTAP-23: Service provider partner entries match approved providers
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-23" @args; return }
$script:checks["XTAP-23"] = { Test-Unapproved (Get-Partner | Where-Object { $_.isServiceProvider }).tenantId }
