# EID-039: Licenses are assigned through groups
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-039" @args; return }
$script:checks["EID-039"] = { Test-Pass ([bool](Get-Data groups | Where-Object { $_.assignedLicenses })) "At least one group assigns licenses." }
