# EID-004: All users are registered for MFA
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-004" @args; return }
$script:checks["EID-004"] = { Test-None (Get-Data registration | Where-Object { -not $_.isMfaRegistered -and $_.userType -ne "guest" }) }
