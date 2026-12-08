# EID-029: Empty synchronized groups are removed at the source
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-029" @args; return }
$script:checks["EID-029"] = { $empty = @(Get-Data groupmembers | Where-Object { -not $_.members }).id; Test-None (Get-Data groups | Where-Object { $_.id -in $empty -and $_.onPremisesSyncEnabled }) }
