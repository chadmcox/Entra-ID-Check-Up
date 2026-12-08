# XTAP-14: Partner device trust is granted only to vetted partners
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-14" @args; return }
$script:checks["XTAP-14"] = { Test-Unapproved (Get-Partner | Where-Object { $t = Get-Effective $_ "inboundTrust"; $t.isCompliantDeviceAccepted -or $t.isHybridAzureADJoinedDeviceAccepted }).tenantId }
