# XTAP-18: Partner automatic redemption is limited to tenants you control
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-18" @args; return }
$script:checks["XTAP-18"] = { Test-Unapproved (Get-Partner | Where-Object { $a = Get-Effective $_ "automaticUserConsentSettings"; $a.inboundAllowed -or $a.outboundAllowed }).tenantId }
