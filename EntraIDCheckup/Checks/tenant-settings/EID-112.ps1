# EID-112: Trusted locations are justified
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-112" @args; return }
$script:checks["EID-112"] = { Test-None (Get-Data locations | Where-Object { $_.isTrusted }) "Review" }
