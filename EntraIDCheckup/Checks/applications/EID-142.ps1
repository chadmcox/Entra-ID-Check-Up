# EID-142: Application file and site permissions are reviewed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-142" @args; return }
$script:checks["EID-142"] = { Test-None (Get-SpName (Get-GraphAppRole "^(Sites|Files)\.").principalId) "Review" }
