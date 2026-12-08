# EID-028: Empty cloud security groups are removed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-028" @args; return }
$script:checks["EID-028"] = { $empty = @(Get-Data groupmembers | Where-Object { -not $_.members }).id; Test-None (Get-Data groups | Where-Object { $_.id -in $empty -and $_.securityEnabled -and -not $_.onPremisesSyncEnabled -and $_.groupTypes -notcontains "Unified" -and -not $_.isAssignableToRole }) }
