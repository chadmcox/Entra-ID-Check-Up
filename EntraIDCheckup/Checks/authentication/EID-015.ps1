# EID-015: Highly privileged administrators are registered for strong MFA
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-015" @args; return }
$script:checks["EID-015"] = { Test-None (Get-Registration (Get-RoleUser).id | Where-Object { -not ($_.methodsRegistered -match "fido2|passKey|windowsHello|x509") }) }
