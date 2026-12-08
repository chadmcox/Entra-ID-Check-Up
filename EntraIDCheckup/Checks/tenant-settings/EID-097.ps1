# EID-097: All custom domains are verified
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-097" @args; return }
$script:checks["EID-097"] = { Test-None (Get-Data domains | Where-Object { -not $_.isVerified }) }
