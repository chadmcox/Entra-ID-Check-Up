# XTAP-24: Multitenant organization membership matches owned tenants
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-24" @args; return }
$script:checks["XTAP-24"] = { Test-Unapproved (Get-Data mto | Where-Object { $_.tenantId -ne $tenant }).tenantId }
