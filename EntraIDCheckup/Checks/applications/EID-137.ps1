# EID-137: Delegated mailbox permissions are reviewed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-137" @args; return }
$script:checks["EID-137"] = { Test-None (Get-SpName (Get-Grant -Scope "(^| )(Mail\.|MailboxSettings\.|EWS\.|full_access_as_user)").clientId) "Review" }
