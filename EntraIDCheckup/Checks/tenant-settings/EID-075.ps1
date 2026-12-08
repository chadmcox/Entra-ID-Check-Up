# EID-075: Home realm discovery policies are in use
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-075" @args; return }
$script:checks["EID-075"] = { Test-None (Get-Data hrd) "Review" }
