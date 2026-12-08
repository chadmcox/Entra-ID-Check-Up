# EID-156: Guest invitations are limited to approved roles
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-156" @args; return }
$script:checks["EID-156"] = { $from = (Get-Data authz).allowInvitesFrom; Test-Pass ($from -in "none", "adminsAndGuestInviters") "allowInvitesFrom=$from" }
