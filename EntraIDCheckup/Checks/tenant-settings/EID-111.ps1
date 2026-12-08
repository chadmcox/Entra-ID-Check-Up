# EID-111: Named locations are defined
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-111" @args; return }
$script:checks["EID-111"] = { Test-Pass (@(Get-Data locations).Count -gt 0) "$(@(Get-Data locations).Count) named locations." }
