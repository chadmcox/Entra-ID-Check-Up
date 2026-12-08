# EID-163: Applications in Directory Writers are justified
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-163" @args; return }
$script:checks["EID-163"] = { Test-None (Get-RoleMember "9360feb5-f418-4baa-8175-e2a00bac4301" | Where-Object { $_.principal.'@odata.type' -match "servicePrincipal$" } | ForEach-Object { $_.principal }) "Review" }
