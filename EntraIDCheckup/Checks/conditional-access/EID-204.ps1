# EID-204: Exclusion groups are in restricted management administrative units
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-204" @args; return }
$script:checks["EID-204"] = { Test-None (Get-ExclusionGroup | Where-Object { -not $_.onPremisesSyncEnabled -and -not $_.isManagementRestricted -and -not $_.isAssignableToRole }) }
