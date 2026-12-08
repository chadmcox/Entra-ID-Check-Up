# EID-047: Inactive guests are removed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-047" @args; return }
$script:checks["EID-047"] = { Test-None (Get-SignInUser | Where-Object { $_.userType -eq "Guest" -and $_.accountEnabled -and (Test-Old $_.createdDateTime $StaleDays) -and (Test-Old $_.signInActivity.lastSuccessfulSignInDateTime $StaleDays) }) }
