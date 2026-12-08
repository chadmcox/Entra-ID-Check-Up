# EID-130: Conditional Access policy count is manageable
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-130" @args; return }
$script:checks["EID-130"] = { Test-Pass (@(Get-Policy).Count -le 150) "$(@(Get-Policy).Count) enabled policies." }
