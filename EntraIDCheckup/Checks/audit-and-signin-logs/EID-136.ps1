# EID-136: No successful legacy authentication sign-ins remain
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-136" @args; return }
$script:checks["EID-136"] = { Test-None (Get-SignIn "status/errorCode eq 0 and (clientAppUsed eq 'IMAP4' or clientAppUsed eq 'POP3' or clientAppUsed eq 'Authenticated SMTP' or clientAppUsed eq 'Exchange ActiveSync' or clientAppUsed eq 'Other clients')" | ForEach-Object { "$($_.userPrincipalName) via $($_.clientAppUsed)" } | Sort-Object -Unique) }
