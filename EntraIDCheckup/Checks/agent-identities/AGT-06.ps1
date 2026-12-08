# AGT-06: Accountability does not depend on one person
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-06" @args; return }
$script:checks["AGT-06"] = { Test-None (Get-Blueprint | Where-Object { @(@(Get-Relation $_ "owners") + @(Get-Relation $_ "sponsors") | Where-Object { $_ } | Sort-Object id -Unique).Count -lt 2 }) }
