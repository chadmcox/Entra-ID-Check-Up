# EID-121: Conditional Access is in use
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-121" @args; return }
$script:checks["EID-121"] = { Test-Pass (@(Get-Policy).Count -gt 0) "$(@(Get-Policy).Count) enabled policies." }
