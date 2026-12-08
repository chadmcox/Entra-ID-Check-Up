# EID-026: Stale cloud-only users are disabled
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-026" @args; return }
$script:checks["EID-026"] = { Test-None (Get-SignInUser | Where-Object { $_.accountEnabled -and $_.userType -eq "Member" -and -not $_.onPremisesSyncEnabled -and $_.id -notin $EmergencyAccountId -and (Test-Old $_.createdDateTime $StaleDays) -and (Test-Old $_.signInActivity.lastSuccessfulSignInDateTime $StaleDays) }) }
