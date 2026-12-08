# EID-149: Repeated account lockouts are investigated
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-149" @args; return }
$script:checks["EID-149"] = { Test-None (Get-SignIn "status/errorCode eq 50053" | Group-Object userPrincipalName | Where-Object { $_.Count -gt 10 } | ForEach-Object { "$($_.Name)=$($_.Count)" }) "Review" }
