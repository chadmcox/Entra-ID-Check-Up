# EID-025: Stale synchronized users are disabled at the source
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-025" @args; return }
$script:checks["EID-025"] = { Test-None (Get-SignInUser | Where-Object { $_.accountEnabled -and $_.onPremisesSyncEnabled -and (Test-Old $_.createdDateTime $StaleDays) -and (Test-Old $_.signInActivity.lastSuccessfulSignInDateTime $StaleDays) }) }
