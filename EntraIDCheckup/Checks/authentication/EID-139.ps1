# EID-139: Passkeys (FIDO2) are enabled
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-139" @args; return }
$script:checks["EID-139"] = { Test-Pass ((Get-Method "Fido2").state -eq "enabled") "state=$((Get-Method 'Fido2').state)" }
