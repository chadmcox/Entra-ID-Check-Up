# EID-074: Claims mapping policies are in use
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-074" @args; return }
$script:checks["EID-074"] = { Test-None (Get-Data claims) "Review" }
