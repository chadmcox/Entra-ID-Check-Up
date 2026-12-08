# XTAP-13: Partner MFA trust is granted only to vetted partners
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-13" @args; return }
$script:checks["XTAP-13"] = { Test-Unapproved (Get-Partner | Where-Object { (Get-Effective $_ "inboundTrust").isMfaAccepted }).tenantId }
