# EID-013: Service principals do not hold unapproved directory roles
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-013" @args; return }
$script:checks["EID-013"] = { Test-None (@(Get-Data assignments) | Where-Object { $_.principal.'@odata.type' -match "servicePrincipal$" } | ForEach-Object { $_.principal }) "Review" }
