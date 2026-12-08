# EID-076: Privileged Identity Management is in use
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-076" @args; return }
$script:checks["EID-076"] = { Test-Pass (@(Get-Data eligible).Count -gt 0) "$(@(Get-Data eligible).Count) eligible assignments." }
