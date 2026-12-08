# XTAP-12: Direct connect is enabled only for approved partners and groups
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-12" @args; return }
$script:checks["XTAP-12"] = { Test-Unapproved (Get-Partner | Where-Object { -not (Test-Blocked (Get-Effective $_ "b2bDirectConnectInbound")) -or -not (Test-Blocked (Get-Effective $_ "b2bDirectConnectOutbound")) }).tenantId }
