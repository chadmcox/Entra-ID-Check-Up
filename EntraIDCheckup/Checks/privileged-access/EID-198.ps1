# EID-198: Privileged roles have recurring access reviews
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-198" @args; return }
$script:checks["EID-198"] = { $text = ConvertTo-Json -InputObject @(Get-Data reviews) -Depth 12; Test-None ($script:criticalRoles.Keys | Where-Object { $text -notmatch $_ } | ForEach-Object { $script:criticalRoles[$_] }) }
