# XTAP-06: Default inbound trust of external MFA and device claims is off
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-06" @args; return }
$script:checks["XTAP-06"] = { $t = (Get-Xtap).inboundTrust; Test-Pass (-not ($t.isMfaAccepted -or $t.isCompliantDeviceAccepted -or $t.isHybridAzureADJoinedDeviceAccepted)) "mfa=$($t.isMfaAccepted); compliant=$($t.isCompliantDeviceAccepted); hybrid=$($t.isHybridAzureADJoinedDeviceAccepted)" }
