# EID-205: Exclusion group protection method is deliberate
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-205" @args; return }
$script:checks["EID-205"] = { Test-None (Get-ExclusionGroup | Where-Object { -not $_.onPremisesSyncEnabled -and -not $_.isAssignableToRole -and -not $_.isManagementRestricted }) "Review" }
