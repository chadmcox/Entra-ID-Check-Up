# EID-140: Microsoft Authenticator is enabled
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-140" @args; return }
$script:checks["EID-140"] = { Test-Pass ((Get-Method "MicrosoftAuthenticator").state -eq "enabled") "state=$((Get-Method 'MicrosoftAuthenticator').state)" }
