# EID-036: Unaccepted guest invitations are removed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-036" @args; return }
$script:checks["EID-036"] = { Test-None (Get-Data usersbasic | Where-Object { $_.externalUserState -eq "PendingAcceptance" -and (Test-Old $_.createdDateTime 30) }) }
