# EID-070: Password change time is synchronized
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-070" @args; return }
$script:checks["EID-070"] = { Test-None (Get-MemberUser | Where-Object { $_.onPremisesSyncEnabled -and -not $_.lastPasswordChangeDateTime }) }
