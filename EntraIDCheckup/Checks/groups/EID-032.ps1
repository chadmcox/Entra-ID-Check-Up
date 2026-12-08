# EID-032: Applications assigned to all users are intentional
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-032" @args; return }
$script:checks["EID-032"] = { Test-None (Get-Data groups | Where-Object { $_.membershipRule -match "user\.objectId\s+-ne\s+null" }) "Review" }
