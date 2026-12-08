# EID-016: Privileged accounts with no recent sign-in are disabled
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-016" @args; return }
$script:checks["EID-016"] = { $ids = @(Get-RoleUser).id; Test-None (Get-SignInUser | Where-Object { $_.id -in $ids -and $_.id -notin $EmergencyAccountId -and $_.accountEnabled -and (Test-Old $_.signInActivity.lastSuccessfulSignInDateTime $StaleDays) }) }
