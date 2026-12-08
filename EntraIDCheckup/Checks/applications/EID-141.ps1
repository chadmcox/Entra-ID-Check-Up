# EID-141: Application mailbox permissions are reviewed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-141" @args; return }
$script:checks["EID-141"] = { Test-None (Get-SpName (Get-GraphAppRole "^(Mail\.|MailboxSettings\.)").principalId) "Review" }
