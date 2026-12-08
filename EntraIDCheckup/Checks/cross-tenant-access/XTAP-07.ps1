# XTAP-07: Default automatic invitation redemption is off
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-07" @args; return }
$script:checks["XTAP-07"] = { $a = (Get-Xtap).automaticUserConsentSettings; Test-Pass (-not ($a.inboundAllowed -or $a.outboundAllowed)) "inbound=$($a.inboundAllowed); outbound=$($a.outboundAllowed)" }
