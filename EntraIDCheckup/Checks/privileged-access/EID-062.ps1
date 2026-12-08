# EID-062: Eligible assignments per role are limited
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-062" @args; return }
$script:checks["EID-062"] = { Test-None (Get-Data eligible | Group-Object roleDefinitionId | Where-Object { $script:criticalRoles.Contains($_.Name) -and $_.Count -gt 10 } | ForEach-Object { "$($script:criticalRoles[$_.Name])=$($_.Count)" }) "Review" }
