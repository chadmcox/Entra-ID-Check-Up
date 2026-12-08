# EID-092: Self-service password reset is enabled for users
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-092" @args; return }
$script:checks["EID-092"] = { Test-None (Get-Data registration | Where-Object { -not $_.isSsprEnabled -and $_.userType -ne "guest" -and -not $_.isAdmin }) "Review" }
